from pathlib import Path
import re,sys
candidate,stock,imports=(Path(p).read_text() for p in sys.argv[1:4])
targets=[
 '$sScS10makeStream2of15bufferingPolicyScSyxG6stream_ScS12ContinuationVyx_G12continuationtxm_AG09BufferingE0Oyx__GtFZ',
 '$sScs10makeStream2of8throwing15bufferingPolicyScsyxs5Error_pG6stream_Scs12ContinuationVyxsAE_p_G12continuationtxm_sAE_pmAI09BufferingF0OyxsAE_p__GtsAE_pRs_rlFZ',
]
pairs=[]
def shape(line):
    m=re.search(r'swiftcc\s+(.+?)\s+@"[^"]+"\((.*?)\)\s*(?:#\d+)?',line)
    assert m,line
    return (m.group(1), re.findall(r'\bptr\b|\bi\d+\b|\bnoalias\b|\bsret\b|\bswiftself\b',m.group(2)))
for prefix,target in zip(('$sScS15StreamABICompatE','$sScs15StreamABICompat'),targets):
    opts=[(m.group(1),line) for line in candidate.splitlines() if line.startswith('define ') and (m:=re.search(r'@"(\$s[^"]+)"\(',line)) and m.group(1).startswith(prefix) and m.group(1).endswith('tFZ')]
    assert len(opts)==1,opts
    name,line=opts[0]
    stockline=next(l for l in stock.splitlines() if l.startswith('declare ') and '@"'+target+'"(' in l)
    print(line);print(stockline)
    assert shape(line)==shape(stockline),(shape(line),shape(stockline))
    assert '_'+target in imports.splitlines(),target
    pairs.append(('_'+name,'_'+target))
Path(sys.argv[4]).write_text(''.join(a+'\t'+b+'\n' for a,b in pairs))
print('PASS two independent stock imports and matching LLVM calling shapes')
