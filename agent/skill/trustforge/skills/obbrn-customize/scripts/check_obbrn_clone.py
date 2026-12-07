"""Check a set of OBBRN (Oracle Banking Branch / Retail Mid Office) clone scripts before they are run.

A new teller transaction screen made as a clone of an existing function code (OBX guide "New Transaction Screen",
for example 1499 from 1401) needs rows in four or more schemas. A missing table does not fail the scripts: it shows
up later as a runtime error (RM-AD-RH-01 when the Routing Hub routes are missing, RM-BC-UR-01 for action URLs).

Usage:  python3 -I check_obbrn_clone.py <folder with the clone .sql scripts>

Exit code 0 = no errors (warnings may remain), 1 = errors: do not run the clone until fixed.
Checks (each maps to a lesson in reference/29-lessons-learned.md):
  tables     every required table is written (INSERT INTO) by some script in the folder        (L21, ref 32 s.10)
  urlpath    action URLs are copied with the function code in their path rewritten (/open/<code>)  (L22)
  plsql      no function declared in a PL/SQL block is called inside a SQL statement (PLS-00231)
  data       no transaction-data table is copied (CMC_TB_ADDT_ATTR_DATA)                         (L23)
  ledger     PRODUCT_EXTENDED_LEDGER: an extended component is not its own parent; no schema prefix (L27)
"""
import os
import re
import sys

REQUIRED = {
    'SMS': ['SMS_TM_MENU', 'SMS_TM_MENU_DESCRIPTION', 'SMS_TM_SERVICE_ACTIVITY', 'SMS_TM_FUNCTIONAL_ACTIVITY',
            'SMS_TM_FUNC_ACTIVITY_DETAIL', 'SMS_TM_ROLE_ACTIVITY', 'SMS_TM_UI_ACTIVITY'],
    'Common Core': ['CMC_TM_SCREEN_CLASS', 'CMC_TM_SCREEN_DS_MAPPING',
                    # Additional Details definition, keyed <component>@<code> (lesson L23)
                    'CMC_TM_ADDT_ATTR_MASTER', 'CMC_TW_ADDT_ATTR_MASTER'],
    'Branch Common': ['SRV_TM_BC_FUNCTION_INDICATOR', 'SRV_TM_BC_FUNCTION_CODE', 'SRV_TM_BC_FUNCTION_PREF',
                      'SRV_TM_BC_FUNCTION_PREF_DTLS', 'SRV_TM_BC_BRANCH_ACCOUNTING', 'SRV_TM_MENU_CONFIG',
                      'SRV_TB_BC_ACTIONS_URL',
                      # not in the OBX guide's list (lesson L21)
                      'SRV_TM_BC_FUNCTION_INDICATOR_ROUTE_DTLS', 'SRV_TM_BC_EXT_API_SYS',
                      'SRV_TM_BC_ACC_ENT_RESTRICTION_DTLS', 'SRV_TM_BRANCH_STATIC_ACCOUNTING'],
    'Transaction': ['SRV_TB_TX_STATIC_TAGS'],
}
WHY = {
    'SRV_TM_BC_FUNCTION_INDICATOR_ROUTE_DTLS': 'Routing Hub routes; without them RM-AD-RH-01 (L21)',
    'SRV_TB_BC_ACTIONS_URL': 'action endpoints; without them RM-BC-UR-01',
    'SRV_TB_TX_STATIC_TAGS': 'till / DR-CR / accounting tags; without them the transaction fails',
    'CMC_TM_ADDT_ATTR_MASTER': 'Additional Details definition @<code>; without it Save fails with GCS-COM-016 (L23)',
    'CMC_TW_ADDT_ATTR_MASTER': 'work copy of the Additional Details definition (L23)',
}
FORBIDDEN = {
    'CMC_TB_ADDT_ATTR_DATA': 'values saved by past transactions (customer data), never part of a clone (L23)',
}


def strip_comments(sql):
    sql = re.sub(r'/\*.*?\*/', ' ', sql, flags=re.S)
    return re.sub(r'--[^\n]*', ' ', sql)


def split_top(s):
    """Split a VALUES / SELECT list on commas outside quotes and parentheses."""
    out, cur, depth, q = [], '', 0, False
    for ch in s:
        if ch == "'":
            q = not q
        elif not q and ch == '(':
            depth += 1
        elif not q and ch == ')':
            depth -= 1
        elif not q and ch == ',' and depth == 0:
            out.append(cur.strip())
            cur = ''
            continue
        cur += ch
    out.append(cur.strip())
    return out


def main(folder):
    errors, warnings, oks = [], [], []
    files = sorted(f for f in os.listdir(folder) if f.lower().endswith(('.sql', '.inc')))
    if not files:
        print(f'No .sql files in {folder}')
        return 1
    texts = {}
    for f in files:
        with open(os.path.join(folder, f), encoding='utf-8', errors='replace') as h:
            texts[f] = strip_comments(h.read())
    clone_files = {f: t for f, t in texts.items() if re.search(r'\bINSERT\s+INTO\b', t, re.I)}

    # tables
    written = {}
    for f, t in clone_files.items():
        for m in re.finditer(r'\bINSERT\s+INTO\s+(?:"?\w+"?\.)?"?(\w+)"?', t, re.I):
            written.setdefault(m.group(1).upper(), set()).add(f)
    for schema, tabs in REQUIRED.items():
        for tab in tabs:
            if tab in written:
                oks.append(f'tables   {schema}.{tab} written by {", ".join(sorted(written[tab]))}')
            else:
                errors.append(f'tables   {schema}.{tab} is not cloned by any script'
                              + (f' ({WHY[tab]})' if tab in WHY else ''))

    # data
    for tab, why in FORBIDDEN.items():
        if tab in written:
            errors.append(f'data     {tab} is copied by {", ".join(sorted(written[tab]))}: {why}')

    # urlpath
    for f, t in clone_files.items():
        for m in re.finditer(r'INSERT\s+INTO\s+\w*\.?SRV_TB_BC_ACTIONS_URL\b(.*?);', t, re.I | re.S):
            body = m.group(1)
            restore = re.search(r'\bFROM\s+\w*_BK\w*', body, re.I)   # a rollback restoring the backup table
            if re.search(r'\bSELECT\b', body, re.I) and not restore \
                    and not re.search(r'REPLACE\s*\(\s*url\b', body, re.I):
                warnings.append(f'urlpath  {f}: action URLs copied without rewriting the function code in the path '
                                f'(/open/<code>) (L22)')

    # plsql
    for f, t in clone_files.items():
        local_funcs = set(n.upper() for n in re.findall(r'\bFUNCTION\s+(\w+)\s+RETURN\b', t, re.I))
        for fn in local_funcs:
            for stmt in re.finditer(r'\b(?:SELECT|VALUES)\b[^;]*?;', t, re.I | re.S):
                # a cursor FOR loop's SELECT ends at LOOP; PL/SQL assignments (:=) are not SQL
                sql = re.split(r'\bLOOP\b|:=', stmt.group(0), flags=re.I)[0]
                if re.search(r'(?<![\w.])' + fn + r'(?![\w(])|(?<![\w.])' + fn + r'\s*\(', sql, re.I) \
                        and not re.search(r'\bFUNCTION\s+' + fn, sql, re.I):
                    errors.append(f'plsql    {f}: local PL/SQL function {fn} used inside a SQL statement '
                                  f'(PLS-00231); write the expression inline')
                    break

    # ledger: OBX extended components (lesson L27, reference 33 section 10)
    for f, t in texts.items():
        for m in re.finditer(r'INSERT\s+INTO\s+("?\w+"?\.)?"?PRODUCT_EXTENDED_LEDGER"?\s*\(([^)]*)\)\s*'
                             r'(?:VALUES\s*\((.*?)\)\s*;|SELECT\b(.*?)\bFROM\b)', t, re.I | re.S):
            cols = [c.strip().strip('"').upper() for c in m.group(2).split(',')]
            vals = split_top(m.group(3) or m.group(4))
            row = dict(zip(cols, vals))
            cca, parent = row.get('CCA_NAME', '').strip("'"), row.get('PARENT_CCA_NAME', '').strip("'")
            if cca and cca == parent:
                if cca.endswith('-extended'):
                    fix = f'an extension names the base component it extends ({cca[:-len("-extended")]})'
                else:
                    fix = ("a new component has PARENT_CCA_NAME NULL and PRODUCT_NAME 'EXTENDED_COMPONENTS', as the "
                           "OBX generator's db/ui-config/config_extended.sql writes it")
                errors.append(f'ledger   {f}: PRODUCT_EXTENDED_LEDGER row for {cca} names itself as PARENT_CCA_NAME; '
                              f'{fix} (L27)')
            elif cca and parent and parent.upper() != 'NULL' and not cca.startswith(parent):
                warnings.append(f'ledger   {f}: extended component {cca} does not start with its parent {parent} '
                                f'(convention <base>-extended); check the parent name (L27)')
            if m.group(1):
                warnings.append(f'ledger   {f}: PRODUCT_EXTENDED_LEDGER is prefixed with schema {m.group(1).strip(".")}; '
                                f'the UI config schema name differs per environment: run the script as its owner')

    for o in oks:
        print('OK    ', o)
    for w in warnings:
        print('WARN  ', w)
    for e in errors:
        print('ERROR ', e)
    print(f'\n{len(errors)} error(s), {len(warnings)} warning(s)')
    return 1 if errors else 0


if __name__ == '__main__':
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(2)
    sys.exit(main(sys.argv[1]))
