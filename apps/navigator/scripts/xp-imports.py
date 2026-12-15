"""Record PE32 imports and compare them with private DLLs and optional XP files."""
import argparse
import pathlib
import sys
import pefile

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("directories", nargs="+", type=pathlib.Path,
                    help="payload then private runtimes in lookup order")
parser.add_argument("--system32", type=pathlib.Path, help="reference XP x86 system32")
args = parser.parse_args()
images = {}
roots = set()
issues = set()
for directory in args.directories + ([args.system32] if args.system32 else []):
    for f in directory.iterdir():
        if f.suffix.lower() in (".dll", ".exe", ".drv") and f.is_file():
            images.setdefault(f.name.lower(), f)
            if directory == args.directories[0]:
                roots.add(f.name.lower())

def read(f, dirs):
    p = pefile.PE(str(f), fast_load=True)
    p.parse_data_directories(directories=dirs)
    return p

exports = {}
def check(name, symbol, seen):
    if name not in images:
        if args.system32 or name.startswith(('api-ms-win-crt-', 'vcruntime', 'msvcp', 'concrt', 'ucrtbase')):
            issues.add("missing file " + name)
        return
    if images[name].parent != args.system32 and name not in visited:
        roots.add(name)
    if name not in exports:
        with read(images[name], [0]) as p:
            table = exports[name] = {}
            if hasattr(p, 'DIRECTORY_ENTRY_EXPORT'):
                for item in p.DIRECTORY_ENTRY_EXPORT.symbols:
                    table['#' + str(item.ordinal)] = item.forwarder
                    if item.name:
                        table[item.name.decode()] = item.forwarder
    if symbol not in exports[name]:
        issues.add("missing export " + name + "!" + symbol)
        return
    forward = exports[name][symbol]
    if forward:
        module, target = forward.decode().rsplit('.', 1)
        if forward in seen:
            issues.add("forwarder cycle " + repr(forward))
        else:
            check(module.lower() + '.dll', target, seen | {forward})

visited = set()
while roots:
    name = roots.pop()
    if name in visited:
        continue
    visited.add(name)
    f = images[name]
    with read(f, [1, 13]) as p:
        o = p.OPTIONAL_HEADER
        version = (o.MajorSubsystemVersion, o.MinorSubsystemVersion)
        print('image', name, hex(p.FILE_HEADER.Machine), '%s.%02d' % version,
              hex(o.DllCharacteristics), sep='\t')
        if p.FILE_HEADER.Machine != 0x14c or version > (5, 1):
            issues.add("check machine/subsystem " + name)
        for kind in ('IMPORT', 'DELAY_IMPORT'):
            for entry in getattr(p, 'DIRECTORY_ENTRY_' + kind, []):
                dll = entry.dll.decode().lower()
                for i in entry.imports:
                    symbol = i.name.decode() if i.name else '#' + str(i.ordinal)
                    print(kind, name, dll, symbol, sep='\t')
                    if kind == 'IMPORT' or dll in images or dll.startswith('concrt'):
                        check(dll, symbol, set())
if not args.system32:
    print("XP system exports not checked. Review delay imports separately.", file=sys.stderr)
for issue in sorted(issues):
    print(issue, file=sys.stderr)
sys.exit(bool(issues))
