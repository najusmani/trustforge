"""Check an OBX-generated UI component (obx ui --ds / --vp ...) before it is run or built (lesson L24).

OBX 14.7 generates code that does not load as-is in some cases, and its local harness needs packages that
`npm install` cannot fetch. This script catches those before the user meets them in the browser or the console.

Usage:  python3 -I check_obx_component.py <component folder, e.g. extension_home\\obx-ds-batch-1599>

Exit code 0 = no errors (warnings may remain), 1 = errors.
Checks:
  ident      a generated JS file declares an identifier with a hyphen (e.g. `var batch-1599EntityModel`, from a
             component name with a hyphen and digits): SyntaxError, the file never loads
  payload    `self.payload` is a plain object but the code calls `self.payload()` / `self.payload(x)` (generated
             parseBeforeSave / parseForEditable): TypeError on save / reload
  harness    the component's node_modules lacks the harness packages (express, gulp, sass ...): `npm install` fails on
             Oracle-internal eslint-config-plato; link OBX's bundled node-v18 node_modules instead (sass is bundled
             flattened: link node_modules\\sass\\sass and add node_modules\\sass to NODE_PATH)
  jetif      oj-bind-if / oj-bind-for-each inside oj-form-layout: "Cannot find closing comment tag" (lesson L25)
  jetbtn     conditional oj-bind-text inside oj-button: label never changes, use label="[[...]]" (lesson L25)
  csroot     startCS.js serves /components from ..\\component-server\\components but that folder is missing (the install
             keeps base components in component-server\\js\\components): the harness cannot load scc / common bundles
"""
import os
import re
import sys

HARNESS = ['express', 'gulp', 'gulp-sass', 'sass', 'gulp-connect', 'portscanner', 'morgan', 'serve-index',
           'http-proxy-middleware', 'fs-extra', 'karma']


def js_files(root):
    src = os.path.join(root, 'src') if os.path.isdir(os.path.join(root, 'src')) else root
    for d, _, files in os.walk(src):
        if 'node_modules' in d:
            continue
        for f in files:
            if f.endswith('.js'):
                yield os.path.join(d, f)


def strip_comments(js):
    js = re.sub(r'/\*.*?\*/', ' ', js, flags=re.S)
    return re.sub(r'(?m)^\s*//.*$', ' ', js)


def main(root):
    errors, warnings, oks = [], [], []
    files = list(js_files(root))
    if not files:
        print(f'No .js files under {root}')
        return 1
    for path in files:
        rel = os.path.relpath(path, root)
        with open(path, encoding='utf-8', errors='replace') as h:
            js = strip_comments(h.read())
        bad = sorted(set(re.findall(r'\b(?:var|let|const|function)\s+([A-Za-z_$][\w$]*-[\w$-]+)', js)))
        for name in bad:
            errors.append(f'ident    {rel}: identifier "{name}" has a hyphen (SyntaxError: file does not load); '
                          f'rename it, for example "{name.replace("-", "")}"')
        if re.search(r'self\.payload\s*=\s*\{', js) and re.search(r'self\.payload\s*\(', js):
            errors.append(f'payload  {rel}: self.payload is a plain object but is called as self.payload(...) '
                          f'(TypeError in parseBeforeSave / parseForEditable)')
    if not any(e.startswith('ident') for e in errors):
        oks.append(f'ident    {len(files)} JS file(s), no hyphenated identifiers')

    # JET view patterns that break at run time (lesson L25)
    src = os.path.join(root, 'src') if os.path.isdir(os.path.join(root, 'src')) else root
    for d, _, fs in os.walk(src):
        for f in fs:
            if not f.endswith('.html'):
                continue
            path = os.path.join(d, f)
            rel = os.path.relpath(path, root)
            with open(path, encoding='utf-8', errors='replace') as h:
                html = re.sub(r'<!--.*?-->', '', h.read(), flags=re.S)
            for block in re.findall(r'<oj-form-layout\b.*?</oj-form-layout>', html, flags=re.S):
                inner = re.sub(r'<oj-form-layout\b', '', block[1:], count=0)
                if '<oj-bind-if' in inner or '<oj-bind-for-each' in inner:
                    errors.append(f'jetif    {rel}: oj-bind-if / oj-bind-for-each inside oj-form-layout; when it is removed '
                                  f'JET fails "Cannot find closing comment tag" and the change is lost. Put the '
                                  f'conditional fields in their own oj-form-layout inside the oj-bind-if')
                    break
            for m in re.finditer(r'<oj-button\b[^>]*>(.*?)</oj-button>', html, flags=re.S):
                body = m.group(1)
                if re.search(r'<oj-bind-text[^>]*value="\[\[[^"]*\?', body):
                    warnings.append(f'jetbtn   {rel}: oj-button with a conditional oj-bind-text label; oj-button reads '
                                    f'its text once, so the label does not change. Use label="[[...]]" instead')

    if os.path.exists(os.path.join(root, 'startCS.js')) or os.path.exists(os.path.join(root, 'gulpfile.js')):
        nm = os.path.join(root, 'node_modules')
        missing = [p for p in HARNESS if not os.path.exists(os.path.join(nm, p, 'package.json'))]
        if missing:
            warnings.append('harness  node_modules lacks ' + ', '.join(missing) + ': do not run npm install '
                            '(eslint-config-plato is Oracle-internal); link OBX\'s bundled node-v18 node_modules '
                            '(junctions), sass -> node_modules\\sass\\sass, NODE_PATH += node_modules\\sass')
        else:
            oks.append('harness  harness packages present')
        cs = os.path.join(root, 'startCS.js')
        if os.path.exists(cs):
            with open(cs, encoding='utf-8', errors='replace') as h:
                if '../component-server/components' in h.read():
                    base = os.path.normpath(os.path.join(root, '..', 'component-server'))
                    if not os.path.isdir(os.path.join(base, 'components')):
                        hint = ' (it has js\\components: link components -> js\\components)' \
                            if os.path.isdir(os.path.join(base, 'js', 'components')) else ''
                        warnings.append(f'csroot   {base}\\components is missing{hint}')
                    else:
                        oks.append('csroot   component-server\\components present')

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
