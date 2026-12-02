from pathlib import Path
import re, sys
candidate, stock, imports = (Path(p).read_text() for p in sys.argv[1:4])
target = '$s7SwiftUI4ViewPAAE22presentationBackgroundyQrqd__AA10ShapeStyleRd__lF'
desc = target + 'QOMQ'
names = set(re.findall(r'@"(\$s[^"]+)"', candidate))
options = sorted(n for n in names if 'compatPresentationBackground' in n and n.endswith('lF') and 'QO' not in n)
assert len(options)==1, options
source=options[0]
assert source+'QOMQ' in names, 'candidate has no genuine opaque descriptor'
def line(ir, sym, prefix):
    return next(l for l in ir.splitlines() if l.startswith(prefix) and '@"'+sym+'"(' in l)
def shape(l):
    before, after=l.split('@"',1)
    ret=re.search(r'swiftcc (.+?) $',before)
    assert ret,l
    args=after.split('"(',1)[1].split(')',1)[0]
    # LLVM pointer attrs may contain nested parentheses, so inspect the whole line.
    allargs=after.split('"(',1)[1].rsplit(')',1)[0]
    return (ret.group(1).strip(), len(re.findall(r'\bptr\b',allargs)), 'sret' in allargs, 'swiftself' in allargs)
a=line(candidate,source,'define ')
b=line(stock,target,'declare ')
print(a)
print(b)
assert shape(a)==shape(b),(shape(a),shape(b))
assert '_'+target in imports.splitlines() and '_'+desc in imports.splitlines(), 'independent object did not emit both required imports'
Path(sys.argv[4]).write_text('_'+source+'\t_'+target+'\n_'+source+'QOMQ\t_'+desc+'\n')
print('PASS callable shape; genuine opaque descriptor; independent client imports both. Not full ABI or device proof.')
