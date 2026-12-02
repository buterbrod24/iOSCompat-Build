"""Compare only LLVM calling shapes, not Swift nominal metadata identity."""
from pathlib import Path
import re,sys
candidate,stock,bridge=(Path(p).read_text() for p in sys.argv[1:4])
def find(ir,name,mode):
    found=[]
    for line in ir.splitlines():
        if not line.startswith(mode+' '): continue
        m=re.search(r'\bswiftcc\s+([^@]+)@(?:"([^"]+)"|([\w.$]+))\(([^()]*)\)',line)
        if m and name in (m.group(2) or m.group(3)):
            args=tuple((a.split()[0], 'swiftself' in a) for a in m.group(4).split(',') if a.strip())
            found.append((line,(m.group(1).strip().split()[-1],args)))
    assert len(found)==1,(name,len(found))
    return found[0]
pairs=[
    (bridge,'ioscompat_jobToUnowned',stock,'$sScJyScJs3JobVncfC'),
    (bridge,'ioscompat_executorJobToJob',stock,'$ss3JobVyABs08ExecutorA0VncfC'),
    (candidate,'compatSameContext',stock,'$sScfsE31isSameExclusiveExecutionContext5otherSbx_tF'),
    (candidate,'compatAssertIsolated',stock,'$ss11GlobalActorPsE14assertIsolated_4file4lineySSyXK_s12StaticStringVSutFZ'),
]
for a,n,b,t in pairs:
    al,ash=find(a,n,'define');bl,bsh=find(b,t,'declare')
    assert ash==bsh,(al,bl,ash,bsh)
    print('PASS calling shape',t,ash)
    print('  ',al);print('  ',bl)
_,a=find(candidate,'ioscompat_isCurrentExecutor','declare')
_,b=find(bridge,'ioscompat_isCurrentExecutor','define')
_,c=find(bridge,'swift_task_isCurrentExecutor','declare')
assert all(x[0]=='i1' and len(x[1])==2 and all(t in ('ptr','i64') and not s for t,s in x[1]) for x in (a,b,c)),(a,b,c)
print('PASS executor bridge two-word shape (not full ABI proof)')
reqs=[
 '$sScF7enqueueyys11ExecutorJobVnFTq', '$sScF7enqueueyys3JobVnFTq',
 '$sScf7enqueueyys11ExecutorJobVnFTq', '$sScf7enqueueyys3JobVnFTq',
 '$sScf31isSameExclusiveExecutionContext5otherSbx_tFTq',
]
for r in reqs:
    assert r in stock,r
    print('OBSERVED protocol requirement descriptor (NOT implemented)',r)
print('TOTAL 5/5 static callable/bridge shape checks; 5/5 descriptor references observed')
