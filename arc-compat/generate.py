from pathlib import Path
import sys
out=Path(sys.argv[1])
out.mkdir(parents=True,exist_ok=True)
registers={
 "release":[1,2,3,4,8,9,10,11,19,20,21,22,23,24,25,26,27,28],
 "retain":[1,2,3,5,6,8,9,10,11,12,13,19,20,21,22,23,24,25,26,27,28]
}
symbols=[(op,r) for op,rs in registers.items() for r in rs]
names=[f'_swift_{op}_x{r}' for op,r in symbols]
assert len(names)==39
lines=['.text','.p2align 2','.subsections_via_symbols']
tests=lines.copy()
gprs=list(range(16))+list(range(19,29))
for op,reg in symbols:
    n=f'_swift_{op}_x{reg}'
    lines.extend([f'.globl {n}',f'{n}:','.cfi_startproc','sub sp, sp, #768','.cfi_def_cfa_offset 768','str x29, [sp, #752]','str x30, [sp, #760]','.cfi_offset w29, -16','.cfi_offset w30, -8','add x29, sp, #752','.cfi_def_cfa w29, 16'])
    lines.extend(f'stp x{i}, x{i+1}, [sp, #{i*8}]' for i in range(0,18,2))
    lines.extend(f'stp q{i}, q{i+1}, [sp, #{160+i*16}]' for i in range(0,32,2))
    lines.extend(['mrs x16, nzcv','mrs x17, fpcr','str x16, [sp, #672]','str x17, [sp, #680]','mrs x16, fpsr','str x16, [sp, #688]',f'mov x0, x{reg}',f'bl _swift_{op}','ldr x16, [sp, #672]','ldr x17, [sp, #680]','msr nzcv, x16','msr fpcr, x17','ldr x16, [sp, #688]','msr fpsr, x16'])
    lines.extend(f'ldp q{i}, q{i+1}, [sp, #{160+i*16}]' for i in range(0,32,2))
    lines.extend(f'ldp x{i}, x{i+1}, [sp, #{i*8}]' for i in range(0,18,2))
    lines.extend(['ldr x29, [sp, #752]','ldr x30, [sp, #760]','add sp, sp, #768','.cfi_def_cfa wsp, 0','ret','.cfi_endproc'])
    # Independent C-callable test driver: use sentinels in every non-reserved
    # non-link GPR, all vector lanes and condition flags; actual pointer only
    # in the specified input register. x16/x17 are linker scratch, x18 reserved.
    t=f'_probe_{op}_x{reg}'
    fail=f'Lfail_{op}_{reg}'
    done=f'Ldone_{op}_{reg}'
    tests.extend([f'.globl {t}',f'{t}:','.cfi_startproc','sub sp, sp, #256','.cfi_def_cfa_offset 256','stp x29, x30, [sp, #240]','.cfi_offset w29, -16','.cfi_offset w30, -8','add x29, sp, #240','.cfi_def_cfa w29, 16','str x0, [sp, #208]'])
    for i in range(19,29,2):
        off=(i-19)*8
        tests.extend([f'stp x{i}, x{i+1}, [sp, #{off}]',f'.cfi_offset w{i}, {off-256}',f'.cfi_offset w{i+1}, {off+8-256}'])
    tests.extend(f'stp q{i}, q{i+1}, [sp, #{80+(i-8)*16}]' for i in range(8,16,2))
    for i in gprs:
        tests.append(f'ldr x{i}, [sp, #208]' if i==reg else f'mov x{i}, #{0x100+i}')
    tests.extend(f'movi v{i}.16b, #{i+1}' for i in range(32))
    tests.extend(['mov x16, #0xa0000000','msr nzcv, x16',f'bl {n}','mrs x17, nzcv','mov x16, #0xa0000000','cmp x17, x16',f'b.ne {fail}'])
    for i in gprs:
        if i==reg:
            tests.extend(['ldr x16, [sp, #208]',f'cmp x{i}, x16'])
        else:
            tests.append(f'cmp x{i}, #{0x100+i}')
        tests.append(f'b.ne {fail}')
    for i in range(32):
        imm=(i+1)*0x101
        tests.extend([f'movz x17, #{imm}',f'movk x17, #{imm}, lsl #16',f'movk x17, #{imm}, lsl #32',f'movk x17, #{imm}, lsl #48'])
        for half in [0,1]:
            tests.extend([f'umov x16, v{i}.d[{half}]','cmp x16, x17',f'b.ne {fail}'])
    tests.extend(['mov w0, #1',f'b {done}',f'{fail}:','mov w0, #0',f'{done}:'])
    tests.extend(f'ldp q{i}, q{i+1}, [sp, #{80+(i-8)*16}]' for i in range(8,16,2))
    tests.extend(f'ldp x{i}, x{i+1}, [sp, #{(i-19)*8}]' for i in range(19,29,2))
    tests.extend(['ldp x29, x30, [sp, #240]','add sp, sp, #256','.cfi_def_cfa wsp, 0','ret','.cfi_endproc'])
(out/'ARCCompat.s').write_text('\n'.join(lines)+'\n')
(out/'Driver.s').write_text('\n'.join(tests)+'\n')
(out/'expected.txt').write_text('\n'.join(names)+'\n')
