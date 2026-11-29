"""Trace direct SSA chains in compiler-generated 64-bit LLVM IR.
Not a full parser: no phi, alias, pointer auth, or cross-function propagation.
"""
import json
import re
import sys
from pathlib import Path

SSA = r'%[-\w.$]+'
ACCESSOR = r'\$s15Synchronization5(Mutex|_Cell)VMa'

def trace(text):
    events = []
    values = {}
    function = None
    for raw in text.splitlines():
        line = raw.strip()
        if line.startswith("define "):
            function = line
            values = {}
        if function is None:
            continue
        if line == "}":
            function = None
            continue
        assign = re.match(r'('+SSA+r')\s*=\s*(.*)', line)
        if assign:
            dst, rhs = assign.groups()
            values.pop(dst, None)
            a = re.search(r'\b(?:call|invoke)\b.*@\"?'+ACCESSOR+r'\"?\(', rhs)
            if a:
                values[dst] = (a[1], "response", None)
                continue
            e = re.match(r'extractvalue %swift\.metadata_response ('+SSA+r'), ([01])\b', rhs)
            if e and e[1] in values and values[e[1]][1] == "response":
                values[dst] = (values[e[1]][0], "metadata" if e[2]=="0" else "state", None)
                continue
            g = re.match(r'getelementptr(?: inbounds)? (ptr|i8|i32|%swift\.vwtable), ptr ('+SSA+r'), (.*)', rhs)
            if g and g[2] in values:
                typ, base, indices = g.groups()
                origin, stage, _ = values[base]
                idx = re.findall(r'i(?:32|64) (-?\d+)', indices)
                if stage == "metadata" and ((typ=="ptr" and idx==["-1"]) or (typ=="i8" and idx==["-8"])):
                    values[dst] = (origin, "table_address", None)
                elif stage == "metadata" and typ in ("i32","i8") and len(idx)==1:
                    values[dst] = (origin, "metadata_field", int(idx[0])*(4 if typ=="i32" else 1))
                elif stage == "table":
                    slot = None
                    if typ=="ptr" and len(idx)==1: slot=int(idx[0])
                    elif typ=="i8" and len(idx)==1 and int(idx[0])%8==0: slot=int(idx[0])//8
                    elif typ=="%swift.vwtable" and len(idx)==2 and idx[0]=="0": slot=int(idx[1])
                    if slot is not None: values[dst] = (origin, "slot_address", slot)
                continue
            l = re.match(r'load (ptr|i32|i64), ptr ('+SSA+r')\b', rhs)
            if l and l[2] in values:
                origin, stage, slot = values[l[2]]
                if stage=="table_address" and l[1]=="ptr":
                    values[dst]=(origin,"table",None)
                elif stage=="slot_address":
                    events.append({"function":function,"origin":origin,"kind":"slot_load","slot":slot,"ir":line})
                    if l[1]=="ptr" and 0<=slot<=7:
                        values[dst]=(origin,"witness_function",slot)
                elif stage=="metadata_field" and l[1] in ("i32","i64"):
                    events.append({"function":function,"origin":origin,"kind":"metadata_field_load","byte_offset":slot,"ir":line})
        c=re.search(r'\b(?:call|invoke)\b.*\s('+SSA+r')\(',line)
        if c and c[1] in values:
            origin,stage,slot=values[c[1]]
            if stage=="witness_function":
                events.append({"function":function,"origin":origin,"kind":"witness_call","slot":slot,"ir":line})
    return {"events":events,"limitations":"Direct textual SSA chains only, 64-bit layouts; no proof of ABI equivalence."}

if __name__=="__main__":
    print(json.dumps(trace(Path(sys.argv[1]).read_text()),indent=2))
