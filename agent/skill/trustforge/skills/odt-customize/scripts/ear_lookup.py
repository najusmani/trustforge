"""Look things up in a FLEXCUBE / OBPM application EAR (or a jar / war) without unpacking it.

Usage:
  python3 -I ear_lookup.py <FCUBS.ear|x.jar|x.war> --class <text>   classes whose name contains <text>; with 6 or fewer
                                                                      matches, prints their members (javap -p) and
                                                                      those of their inner classes ($Request ...)
  python3 -I ear_lookup.py <ear> --string <text>                     classes whose string constants contain <text>
                                                                      (an extension key, an error code such as
                                                                      PA-TXP-083, a PL/SQL package name, a log text)
  python3 -I ear_lookup.py <ear> --key <KEY>                         where a PMTM_EXTENSION_CLASSES key is used
                                                                      (exact string match)
  python3 -I ear_lookup.py <ear> --jars                              the archives inside, with sizes
Reads nested archives in memory (EAR -> jar/war -> WEB-INF/lib/*.jar). Only reads bytes: no class is loaded or run.
`javap` (any JDK) is used for member lists when it is on PATH; otherwise only names are printed.
Reference 34 explains the EAR layout; reference 35 maps every OBPM extension key to its interface.
"""
import io
import os
import shutil
import struct
import subprocess
import sys
import tempfile
import zipfile

MAX_NESTED = 200 * 1024 * 1024


def archives(path):
    """Yield (archive label, ZipFile) for the file and every jar/war nested in it."""
    top = zipfile.ZipFile(path)
    yield os.path.basename(path), top
    for n in top.namelist():
        if n.endswith(('.jar', '.war')) and top.getinfo(n).file_size < MAX_NESTED:
            try:
                z = zipfile.ZipFile(io.BytesIO(top.read(n)))
            except zipfile.BadZipFile:
                continue
            yield n, z
            for m in z.namelist():
                if m.endswith('.jar') and 'WEB-INF/lib/' in m and z.getinfo(m).file_size < MAX_NESTED:
                    try:
                        yield f'{n}!{m}', zipfile.ZipFile(io.BytesIO(z.read(m)))
                    except zipfile.BadZipFile:
                        continue


def strings(data):
    """String constants (CONSTANT_String targets) of a class file."""
    if data[:4] != b'\xca\xfe\xba\xbe':
        return []
    n = struct.unpack('>H', data[8:10])[0]
    i, k, utf, refs = 10, 1, {}, []
    sizes = {3: 5, 4: 5, 7: 3, 9: 5, 10: 5, 11: 5, 12: 5, 15: 4, 16: 3, 17: 5, 18: 5, 19: 3, 20: 3}
    while k < n:
        t = data[i]
        if t == 1:
            ln = struct.unpack('>H', data[i + 1:i + 3])[0]
            utf[k] = data[i + 3:i + 3 + ln].decode('utf-8', 'replace')
            i += 3 + ln
        elif t == 8:
            refs.append(struct.unpack('>H', data[i + 1:i + 3])[0])
            i += 3
        elif t in (5, 6):
            i += 9
            k += 1
        elif t in sizes:
            i += sizes[t]
        else:
            return []
        k += 1
    return [utf.get(r, '') for r in refs]


def find_classes(path, text):
    t = text.replace('.', '/').lower()
    for label, z in archives(path):
        for n in z.namelist():
            if n.endswith('.class') and t in n.lower() and '$' not in n.rsplit('/', 1)[-1]:
                yield label, n, z


def javap(hits):
    if not shutil.which('javap'):
        print('(javap not on PATH: install a JDK to see members)')
        return
    with tempfile.TemporaryDirectory() as d:
        names = []
        for label, n, z in hits:
            base = n[:-6]
            for m in z.namelist():
                if m == n or (m.startswith(base + '$') and m.endswith('.class')):
                    dest = os.path.join(d, *m.split('/'))
                    os.makedirs(os.path.dirname(dest), exist_ok=True)
                    with open(dest, 'wb') as h:
                        h.write(z.read(m))
                    names.append(m[:-6].replace('/', '.'))
        r = subprocess.run(['javap', '-p', '-cp', d] + names, capture_output=True, text=True, errors='replace')
        print(r.stdout or r.stderr)


def main(a):
    if len(a) < 2 or a[1] not in ('--class', '--string', '--key', '--jars') or (a[1] != '--jars' and len(a) < 3):
        raise SystemExit(__doc__)
    path, mode = a[0], a[1]
    if mode == '--jars':
        top = zipfile.ZipFile(path)
        for i in sorted(top.infolist(), key=lambda x: x.filename):
            print(f'{i.file_size // 1024:>8} KB  {i.filename}')
        return
    if mode == '--class':
        hits = list(find_classes(path, a[2]))
        for label, n, _ in hits[:200]:
            print(f'{label}: {n[:-6].replace("/", ".")}')
        print(f'{len(hits)} class(es)')
        if 0 < len(hits) <= 6:
            javap(hits)
        return
    want = a[2]
    count = 0
    for label, z in archives(path):
        for n in z.namelist():
            if not n.endswith('.class'):
                continue
            found = [s for s in strings(z.read(n)) if (s == want if mode == '--key' else want in s)]
            if found:
                count += 1
                print(f'{label}: {n[:-6].replace("/", ".")}  {found[0][:120]!r}')
    print(f'{count} class(es)')


if __name__ == '__main__':
    main(sys.argv[1:])
