"""Check a FLEXCUBE release JS file (<FID>_CUSTOM.js, _CLUSTER.js) against how the FCJ web framework calls it.

Usage: python3 -I check_release_js.py <file.js> [more files] [--kernel <FID>_KERNEL.js]

Facts this checks (read from FCJNeoWeb 14.7 ExtensibleUtil.js / ExtFuncs.js, reference 34 section 3):
- The framework calls <event>_KERNEL, then <event>_CLUSTER, then <event>_CUSTOM. Each must return true; anything else
  (false, or undefined from a missing return) stops the action with no message. None of them replaces another.
- Calls go through `new Function("return " + name + "_CUSTOM(arg)")` inside try { } catch (e) { }: a hook that is
  misspelt, or that throws, is skipped silently and the action continues.
Rules:
  [noreturn] error   - a fnPre* hook with no `return true` (undefined stops Save/New/... silently);
             warning for other hooks (the later layers' hooks and the rest of that framework step are skipped)
  [blocked]  warning - with --kernel: the kernel hook for the same event never returns true, so this CUSTOM hook
             never runs (Oracle's own kernel JS has such hooks)
  [dup]      error   - the same function defined twice in a file (the last definition wins, the first never runs)
  [event]    warning - a layer-suffixed function the framework never calls (typo, or an event that does not exist)
  [layer]    warning - a _CUSTOM file defining _KERNEL / _CLUSTER functions (replaces Oracle's own hook)
Not a JS parser: braces are matched after removing comments and strings.
"""
import re
import sys

# Events the framework calls by name (fnEventsHandler / direct calls), 14.7. `_Child` variants are called for child
# and screen-child functions.
EXACT = set("""
fnPostAddRow fnPostChangeVersion fnPostClose fnPostConfirm fnPostCopy fnPostDelete fnPostEnrichDetails fnPostEnterQuery
fnPostExecuteQuery fnPostExecuteQuery_sum fnPostFocus fnPostHold fnPostLiquidate fnPostLoad fnPostLoad_Sum
fnPostLoadDashboard fnPostNew fnPostOnlineAuthorize fnPostProcessFields fnPostProcessRequest fnPostProductPickup
fnPostReOpen fnPostRefreshSummary fnPostResetIndex fnPostReverse fnPostRollover fnPostSave fnPostSaveFailure
fnPostShowDetail_Sum fnPostUnlock fnPostAuthorize fnPaintCustomSignView fnPreCustomSignViewF12 fnPreCustomViewF11
fnPreAuthorize fnPreClose fnPreConfirm fnPreCopy fnPreDelete fnPreEnrichDetails fnPreEnterQuery fnPreExecuteQuery
fnPreExecuteQuery_sum fnPreExit fnPreHold fnPreLiquidate fnPreLoad fnPreLoad_Sum fnPreNew fnPreOnlineAuthorize
fnPreProcessFields fnPreProcessRequest fnPreProductPickup fnPreReOpen fnPreRefreshSummary fnPreReverse fnPreRollover
fnPreSave fnPreShowDetailScreen fnPreShowDetail_Sum fnPreUnlock fnSetHotKeyBranch fnAmountF12
""".split())
# Events called with a suffix: block id, LOV id, screen name, tab id, function id, section action.
PREFIX = """
fnPostAddNewRow fnPostAddRow fnPreAddRow fnPostDelRow fnPreDelRow fnPostDeleteRow fnPreDeleteRow fnPostDispLov
fnPreDispLov fnPostReturnValToParent fnPostRow_onClick fnPostMoveNext fnPreMoveNext fnPostMovePrev fnPreMovePrev
fnPostNavigate fnPreNavigate fnPostShowDescendants fnPreShowDescendants fnPostChangeVersion fnPreChangeVersion
fnPreSave fnPreExit fnPostSection fnCallDetail fnPreShowDashboardCol fnInTab fnOutTab
fnPostClassDefault fnPreClassDefault fnPostClose fnPostDependentSubSys fnPreDependentSubSys fnPostLaunchForm
fnPreLaunchForm fnPostLaunchServiceScr fnPreLaunchServiceScr fnPostLoad fnPreLoad fnPostPickUpSubSystem
fnPrePickUpSubSystem fnPostProcessAuthOnLoad fnPreProcessAuthOnLoad
""".split()
LAYER = re.compile(r'^(?P<ev>\w+?)(?P<child>_Child)?_(?P<layer>KERNEL|CLUSTER|CUSTOM)$')


def strip(text):
    """Blank out comments and string literals, keeping offsets and newlines."""
    out = []
    i, n = 0, len(text)
    while i < n:
        c = text[i]
        if text.startswith('//', i):
            j = text.find('\n', i)
            j = n if j < 0 else j
            out.append(' ' * (j - i)); i = j
        elif text.startswith('/*', i):
            j = text.find('*/', i + 2)
            j = n if j < 0 else j + 2
            out.append(re.sub(r'[^\n]', ' ', text[i:j])); i = j
        elif c in '"\'`':
            j = i + 1
            while j < n and text[j] != c and text[j] != '\n':
                j += 2 if text[j] == '\\' else 1
            out.append(c + ' ' * (min(j, n) - i - 1) + (c if j < n else '')); i = j + 1
        else:
            out.append(c); i += 1
    return ''.join(out)


def functions(s):
    """(name, line, body) for each `function name(...) { ... }`, matched by braces."""
    for m in re.finditer(r'\bfunction\s+(\w+)\s*\([^)]*\)\s*\{', s):
        depth, j = 1, m.end()
        while j < len(s) and depth:
            depth += {'{': 1, '}': -1}.get(s[j], 0)
            j += 1
        yield m.group(1), s.count('\n', 0, m.start()) + 1, s[m.end():j - 1]


def known(ev):
    if ev in EXACT:
        return True
    return any(ev.startswith(p + '_') and len(ev) > len(p) + 1 for p in PREFIX)


def no_return(body):
    return not re.search(r'\breturn\s+[^;\s]', body)


def dead_hooks(path):
    """Events whose KERNEL hook returns nothing: the framework never reaches CLUSTER / CUSTOM for them."""
    s = strip(open(path, encoding='utf-8', errors='replace').read())
    out = set()
    for name, _, body in functions(s):
        m = LAYER.match(name)
        if m and m.group('layer') == 'KERNEL' and no_return(body):
            out.add(m.group('ev') + (m.group('child') or ''))
    return frozenset(out)


def check(path, kernel_dead=frozenset()):
    raw = open(path, encoding='utf-8', errors='replace').read()
    s = strip(raw)
    errors, warnings = [], []
    seen = {}
    custom_file = re.search(r'_CUSTOM\.js$', path, re.I)
    for name, line, body in functions(s):
        if name in seen:
            errors.append(f'[dup] line {line}: {name} is defined again (first at line {seen[name]}); '
                          'only this last definition runs')
        seen.setdefault(name, line)
        m = LAYER.match(name)
        if not m:
            continue
        ev = m.group('ev')
        if not known(ev):
            warnings.append(f'[event] line {line}: {name} - the framework never calls "{ev}"; check the event name '
                            '(reference 34 section 3)')
        if custom_file and m.group('layer') != 'CUSTOM':
            warnings.append(f'[layer] line {line}: {name} in a CUSTOM file replaces the {m.group("layer")} hook '
                            "Oracle ships; name it _CUSTOM unless replacing Oracle's code is intended")
        if no_return(body):
            msg = (f'[noreturn] line {line}: {name} never returns a value; undefined counts as false, so the '
                   'framework stops there with no message. End it with `return true;`')
            if ev.startswith('fnPre'):
                errors.append(msg)
            else:
                warnings.append(msg + ' (the later layers and the rest of that step are skipped)')
        key = ev + (m.group('child') or '')
        if m.group('layer') == 'CUSTOM' and key in kernel_dead:
            warnings.append(f'[blocked] line {line}: {name} never runs - {key}_KERNEL returns nothing and the '
                            'framework stops before CLUSTER / CUSTOM. Do the work in another event')
    return errors, warnings


def main(paths):
    kernel = frozenset()
    if '--kernel' in paths:
        i = paths.index('--kernel')
        kernel = dead_hooks(paths[i + 1])
        paths = paths[:i] + paths[i + 2:]
    if not paths:
        raise SystemExit(__doc__)
    total = 0
    for p in paths:
        e, w = check(p, kernel)
        total += len(e)
        print(f'== {p}: {len(e)} error(s), {len(w)} warning(s)')
        for x in e:
            print('ERROR  ', x)
        for x in w:
            print('WARNING', x)
    sys.exit(1 if total else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
