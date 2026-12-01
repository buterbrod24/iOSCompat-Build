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
targets = {target for _, target in aliases}
reason_imports = {n for n in imports if n.startswith(('_$s8StoreKit11TransactionV6ReasonV', '_$s8StoreKit11TransactionV6reason'))}
assert reason_imports == targets, ('uncovered reason imports', reason_imports - targets, targets - reason_imports)
for source, target in aliases:
    assert target in imports, ('missing unchanged client import', target)
    assert source in exports and target in exports, ('missing export', source, target)
    assert exports[source] == exports[target], ('alias address mismatch', source, target)
    matches = [line for line in bindings if target in line.split()]
    assert len(matches) == 1 and 'from libStoreKitCompat' in matches[0], ('incorrect provider', target, matches)
    print('PASS exact alias and independent client provider', target)
legacy = [
    '_$s8StoreKit11TransactionV18subscriptionStatusAA7ProductV16SubscriptionInfoV0E0VSgvg',
    '_$s8StoreKit11TransactionV18subscriptionStatusAA7ProductV16SubscriptionInfoV0E0VSgvgTu',
    '_$s8StoreKit7ProductV16SubscriptionInfoV07RenewalE0V11renewalDate10Foundation0H0VSgvg',
]
assert set(legacy) <= exports.keys(), ('missing previous exports', set(legacy)-exports.keys())
print(f'TOTAL {len(aliases)}/{len(aliases)} static link gates; prior exports 3/3; no proof of device behavior or nominal identity with Apple type.')
