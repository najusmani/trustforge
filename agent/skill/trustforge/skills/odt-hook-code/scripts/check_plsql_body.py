"""Static checks on a hand-written PL/SQL package body before it is compiled (lessons L6/L7 in
reference/29-lessons-learned.md). It does not replace the compiler; it catches mistakes that show up only at
compile time in the bank's environment, when TrustForge cannot compile.

Usage: python3 -I check_plsql_body.py <package_body.sql> [more files]

Checks:
  order   package-level variable/constant/type/cursor declarations after the first procedure or function body
          (PLS-00103 "Encountered the symbol ... when expecting begin end function pragma procedure")
  blocks  IF / END IF, LOOP / END LOOP, CASE / END CASE and parentheses balance per subprogram
  ends    every PROCEDURE/FUNCTION body that names itself at END uses the same name
  sqlfn   a function declared only in the body (not the spec) called inside a SQL statement (PLS-00231, lesson L7);
          the spec is read from a .spc/.pks file next to the body
  commit  COMMIT / ROLLBACK in a screen hook package (<MOD>PKS_<FID>_CUSTOM/_KERNEL/_CLUSTER) outside an
          autonomous-transaction subprogram: the framework owns the transaction (lesson L26)
Warnings (reported, exit code unchanged; lesson L26, reference 33):
  swallow a WHEN OTHERS handler that neither raises, returns FALSE, sets an error code nor logs an error
          (Pr_Appendtbl / Pr_Log_Error): the failure is lost and the caller (EOD, the screen) sees success
  envhard environment values in code: database links (tab@link), wallet paths, literal URLs, absolute directory
          paths. Keep them in CSTB_PARAM, a synonym or a DBA directory created by the installer
Exit code 1 when an error is found.
"""
import re
import sys

SUB = re.compile(r"^\s*(PROCEDURE|FUNCTION)\s+([A-Z0-9_$#]+)", re.I)
DECL = re.compile(r"^\s*([A-Z][A-Z0-9_$#]*)\s+(CONSTANT\b|EXCEPTION\b|CURSOR\b|TYPE\b|SUBTYPE\b|"
                  r"[A-Z0-9_$#.]+(%ROWTYPE|%TYPE)|VARCHAR2|NUMBER|PLS_INTEGER|BINARY_INTEGER|BOOLEAN|DATE|CHAR|"
                  r"CLOB|INTEGER|TIMESTAMP|[A-Z0-9_$#]+\.[A-Z0-9_$#]+)", re.I)
TYPE_OR_CURSOR = re.compile(r"^\s*(TYPE|SUBTYPE|CURSOR)\s+[A-Z0-9_$#]+", re.I)


def strip(text, keep_strings=False):
    """Blank out comments and (unless keep_strings) string literals, keeping line numbers."""
    out, i, n = [], 0, len(text)
    while i < n:
        if text.startswith("--", i):
            j = text.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i))
            i = j
        elif text.startswith("/*", i):
            j = text.find("*/", i + 2)
            j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", text[i:j]))
            i = j
        elif text[i] == "'":
            j = i + 1
            while j < n:
                if text[j] == "'" and j + 1 < n and text[j + 1] == "'":
                    j += 2
                    continue
                if text[j] == "'":
                    break
                j += 1
            body = text[i + 1:j] if keep_strings else re.sub(r"[^\n]", " ", text[i + 1:j])
            out.append("'" + body + "'")
            i = j + 1
        else:
            out.append(text[i])
            i += 1
    return "".join(out)


def spec_functions(path, s):
    """Function names declared in the package spec: a sibling .spc/.pks file or a PACKAGE (not BODY) in the file."""
    import os
    texts = []
    stem = os.path.splitext(path)[0]
    for ext in (".spc", ".pks", ".SPC", ".PKS"):
        if os.path.exists(stem + ext):
            texts.append(strip(open(stem + ext, encoding="utf-8", errors="replace").read()))
    m = re.search(r"PACKAGE\s+(?!BODY\b)[A-Z0-9_$#.\"]+\s+(IS|AS)\b(.*?)\bEND\b", s, re.I | re.S)
    if m:
        texts.append(m.group(2))
    if not texts:
        return None
    return {n.upper() for t in texts for n in re.findall(r"\bFUNCTION\s+([A-Z0-9_$#]+)", t, re.I)}


def check_sql_private_functions(path, s):
    """PLS-00231: a function declared only in the package body cannot be called inside a SQL statement."""
    errs = []
    body_fns = {n.upper() for n in re.findall(r"^\s*FUNCTION\s+([A-Z0-9_$#]+)", s, re.I | re.M)}
    public = spec_functions(path, s)
    private = body_fns - (public or set())
    if not private:
        return errs
    for m in re.finditer(r"\b(INSERT\s+INTO|UPDATE\s+[A-Z0-9_$#.]+\s+SET|DELETE\s+FROM|MERGE\s+INTO|SELECT)\b[^;]*;",
                         s, re.I | re.S):
        stmt = m.group(0)
        for name in sorted(private):
            for u in re.finditer(rf"(?<![A-Z0-9_$#.]){re.escape(name)}\b", stmt, re.I):
                line = s.count("\n", 0, m.start() + u.start()) + 1
                note = "" if public is not None else " (no spec found: pass the .spc next to the body to confirm)"
                errs.append(f"{path}:{line}: [sqlfn] {name} is not in the package spec and is used inside a SQL "
                            f"statement (PLS-00231): assign it to a local variable before the statement{note}")
                break
    return errs


HOOK_PKG = re.compile(r'PACKAGE\s+BODY\s+"?(?:[A-Z0-9_$#]+"?\."?)?([A-Z]{2}PKS_[A-Z0-9]{8}_(?:CUSTOM|KERNEL|CLUSTER))"?',
                      re.I)
HANDLED = re.compile(r"\bRAISE\b|\bRAISE_APPLICATION_ERROR\b|\bRETURN\s+FALSE\b|\bPR_APPENDTBL\b|\bPR_LOG_ERROR\b|"
                     r"\b[A-Z0-9_$#]*(ERR|RET|STATUS)[A-Z0-9_$#]*\s*:=|\bRETURN\s+(?!TRUE\b)[A-Z0-9_$#'(]", re.I)


def line_of(s, pos):
    return s.count("\n", 0, pos) + 1


def check_commit(path, s, bodies):
    """COMMIT / ROLLBACK inside a screen hook package, outside an autonomous-transaction subprogram."""
    errs = []
    m = HOOK_PKG.search(s)
    if not m:
        return errs
    lines = s.split("\n")
    for c in re.finditer(r"\b(COMMIT|ROLLBACK)\s*;", s, re.I):
        no = line_of(s, c.start())
        seg = next(("\n".join(lines[a - 1:b]) for _, a, b in bodies if a <= no <= b), "")
        if re.search(r"PRAGMA\s+AUTONOMOUS_TRANSACTION", seg, re.I):
            continue
        errs.append(f"{path}:{no}: [commit] {c.group(1).upper()} in hook package {m.group(1).upper()}: the screen "
                    f"framework commits or rolls back the whole request; a commit here keeps half a request when a "
                    f"later step fails. Remove it, or move the write to an autonomous-transaction procedure (logs only)")
    return errs


def check_swallow(path, s, raw):
    """WHEN OTHERS handlers that lose the error (raw: original text, for the tf-ok marker comment)."""
    warns = []
    for h in re.finditer(r"\bWHEN\s+OTHERS\s+THEN\b", s, re.I):
        rest = s[h.end():]
        stop = re.search(r"\bWHEN\s+[A-Z0-9_$#.]+\s+THEN\b|\bEND\b(?!\s+(IF|LOOP|CASE)\b)\s*[A-Z0-9_$#\"]*\s*;|"
                         r"\bEXCEPTION\b", rest, re.I)
        body = rest[:stop.start()] if stop else rest
        if HANDLED.search(body) or re.search(r"--\s*tf-ok\b", raw[h.start():h.end() + len(body) + 1], re.I):
            continue  # handled, or marked deliberately non-fatal: -- tf-ok: <reason>
        what = re.sub(r"\s+", " ", body).strip()[:70] or "(empty)"
        warns.append(f"{path}:{line_of(s, h.start())}: [swallow] WHEN OTHERS does not raise, return FALSE, set an "
                     f"error code or log an error -> {what}")
    return warns


def check_envhard(path, s, sk):
    """Environment values written into code (s: strings blanked, sk: strings kept; comments blanked in both)."""
    warns = []
    lines = s.split("\n")
    for m in re.finditer(r"(?<![A-Z0-9_$#'])([A-Z][A-Z0-9_$#]*)@([A-Z][A-Z0-9_$#.]*)", s, re.I):
        no = line_of(s, m.start())
        if lines[no - 1].lstrip().startswith("@"):
            continue  # SQL*Plus script call
        warns.append(f"{path}:{no}: [envhard] database link @{m.group(2)}: use a synonym created by the installer, "
                     f"so the code is the same in every environment")
    pats = [(r"'file:[^']*'", "wallet / file path"), (r"'https?://[^']*'", "literal URL"),
            (r"\bDIRECTORY\s+[A-Z0-9_$#\"]+\s+AS\s+'[^']*'", "absolute directory path")]
    for pat, what in pats:
        for m in re.finditer(pat, sk, re.I):
            warns.append(f"{path}:{line_of(sk, m.start())}: [envhard] {what} -> {m.group(0)[:60]}: keep it in "
                         f"CSTB_PARAM (or the installer's environment script), not in the code")
    return warns


def check(path):
    errs = []
    raw = open(path, encoding="utf-8", errors="replace").read()
    s = strip(raw)
    lines = s.split("\n")
    pb = re.search(r'\bPACKAGE\s+BODY\s+(?:"?[A-Z0-9_$#]+"?\.)?"?([A-Z0-9_$#]+)', s, re.I)
    is_body = bool(pb)  # [order] applies to package bodies only
    pkg_name = pb.group(1).upper() if pb else None
    # subprograms at package level: from header to matching END <name>; (or the next top-level header)
    depth_name = None
    seen_sub = False
    bodies = []  # (name, start, end)
    last_sig, last_no = "", 0  # last non-blank line (comments/strings blanked)
    for no, line in enumerate(lines, 1):
        u = line.upper()
        if depth_name is None:
            m = SUB.match(u)
            if m:
                depth_name = m.group(2)
                start = no
                seen_sub = True
                continue
            if re.match(r"^\s*(CREATE\s+OR\s+REPLACE\s+)?PACKAGE\s+BODY\b", u) or re.match(r"^\s*END\s*[A-Z0-9_$#]*\s*;\s*$", u):
                continue
            if is_body and seen_sub and (DECL.match(u) or TYPE_OR_CURSOR.match(u)) and not re.match(r"^\s*(BEGIN|END|IF|ELSE|ELSIF|RETURN|NULL)\b", u):
                errs.append(f"{path}:{no}: [order] package-level declaration after a procedure/function body "
                            f"(PLS-00103): move it above the first procedure/function -> {raw.split(chr(10))[no-1].strip()[:80]}")
        else:
            if re.match(rf"^\s*END\s+{re.escape(depth_name)}\s*;", u):
                bodies.append((depth_name, start, no))
                depth_name = None
            elif SUB.match(u) and re.match(r"^\s*END\s*;\s*$", last_sig):
                # previous subprogram closed with a bare "END;" (valid PL/SQL): close it, open this one
                bodies.append((depth_name, start, last_no))
                depth_name = SUB.match(u).group(2)
                start = no
            elif pkg_name and re.match(rf'^\s*END\s+"?{re.escape(pkg_name)}"?\s*;\s*$', u) and \
                    re.match(r"^\s*END\s*;\s*$", last_sig):
                # last subprogram closed with a bare "END;", then the package's own END <name>;
                bodies.append((depth_name, start, last_no))
                depth_name = None
        if u.strip():
            last_sig, last_no = u, no
    for name, a, b in bodies:
        seg = "\n".join(lines[a - 1:b]).upper()
        ifs = len(re.findall(r"(?<![A-Z0-9_$#])IF\b", seg)) - 2 * len(re.findall(r"\bEND\s+IF\b", seg))
        loops = len(re.findall(r"\bLOOP\b", seg)) - 2 * len(re.findall(r"\bEND\s+LOOP\b", seg))
        cases = len(re.findall(r"(?<![A-Z0-9_$#])CASE\b", seg)) - 2 * len(re.findall(r"\bEND\s+CASE\b", seg))
        par = seg.count("(") - seg.count(")")
        if ifs:
            errs.append(f"{path}:{a}: [blocks] {name}: {ifs:+d} IF without END IF")
        if loops:
            errs.append(f"{path}:{a}: [blocks] {name}: {loops:+d} LOOP without END LOOP")
        if par:
            errs.append(f"{path}:{a}: [blocks] {name}: parentheses unbalanced ({par:+d})")
        # CASE expressions end with END (not END CASE); only report a surplus of END CASE
        if cases < 0:
            errs.append(f"{path}:{a}: [blocks] {name}: END CASE without CASE")
    if depth_name is not None:
        errs.append(f"{path}:{start}: [ends] {depth_name}: no matching END {depth_name};")
    errs += check_sql_private_functions(path, s)
    errs += check_commit(path, s, bodies)
    warns = check_swallow(path, s, raw) + check_envhard(path, s, strip(raw, keep_strings=True))
    print(f"{path}: {len(bodies)} subprograms checked, {len(errs)} error(s), {len(warns)} warning(s)")
    for e in errs:
        print("  ERROR", e)
    for w in warns:
        print("  WARN ", w)
    return errs


if __name__ == "__main__":
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    bad = [e for p in sys.argv[1:] for e in check(p)]
    sys.exit(1 if bad else 0)
