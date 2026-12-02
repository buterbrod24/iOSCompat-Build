from pathlib import Path
import sys
lines=Path(sys.argv[1]).read_text().splitlines()
legacy=['_$sScF7enqueueyyScJFTq','_$sScf7enqueueyyScJFTq','_$sScfScFTb','_$sScf23asUnownedSerialExecutorSceyFTq']
modern=['_$sScF7enqueueyys11ExecutorJobVnFTq','_$sScF7enqueueyys3JobVnFTq','_$sScf7enqueueyys11ExecutorJobVnFTq','_$sScf7enqueueyys3JobVnFTq','_$sScf31isSameExclusiveExecutionContext5otherSbx_tFTq']
optional=['_$sScf13checkIsolatedyyFTq','_$sScf25isIsolatingCurrentContextSbSgyFTq']
for n in legacy:
    match=[l for l in lines if n in l.split()]
    assert len(match)==1 and 'weak' not in match[0] and 'from libswift_Concurrency' in match[0],(n,match)
    print('PASS native required legacy descriptor',n)
for n in modern+optional:
    match=[l for l in lines if n in l.split()]
    if not match:
        print('NOT EMITTED',n)
        assert n in optional,('fixture does not exercise all five new requirements',n)
        continue
    assert len(match)==1 and 'weak' in match[0] and 'from libswift_Concurrency' in match[0],(n,match)
    print('PASS native weak descriptor',n)
print('COMPLETE: 4 legacy and 5 new requirements validated; optional imports weak if emitted.')
