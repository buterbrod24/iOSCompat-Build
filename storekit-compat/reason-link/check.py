from pathlib import Path
import sys
aliases = [line.split() for line in Path(sys.argv[1]).read_text().splitlines() if line.strip()]
imports = set(Path(sys.argv[2]).read_text().splitlines())
exports = {}
for line in Path(sys.argv[3]).read_text().splitlines():
    parts = line.split()
    if len(parts) == 3:
        try: exports[parts[2]] = int(parts[0], 16)
        except ValueError: pass
bindings = Path(sys.argv[4]).read_text().splitlines()
for source, target in aliases:
    assert target in imports, ('missing unchanged client import', target)
    assert source in exports and target in exports, ('missing export', source, target)
    assert exports[source] == exports[target], ('alias address mismatch', source, target)
    matches = [line for line in bindings if target in line.split()]
    assert len(matches) == 1 and 'from libStoreKitCompat' in matches[0], ('incorrect provider', target, matches)
    print('PASS exact alias and independent client provider', target)
print('TOTAL 4/4 static link gates; no proof of device behavior or nominal identity with Apple type.')
