"""Conservative textual LLVM IR inventory, not an ABI verifier."""
import re
import json
import sys
from pathlib import Path

ACCESSORS = ("$s15Synchronization5MutexVMa", "$s15Synchronization5_CellVMa")
SSA = r'%[-\w.$]+'

def inspect(text):
    functions = []
    current = None
    for line in text.splitlines():
        if line.startswith("define "):
            current = {"definition": line, "accessor_calls": [], "response_extracts": [],
                       "negative_geps": [], "witness_named_geps": [], "indirect_calls": []}
        if current is None:
            continue
        if re.search(r'\b(?:call|invoke)\b', line):
            for name in ACCESSORS:
                if re.search(re.escape(name) + r'"?\s*\(', line):
                    current["accessor_calls"].append({"symbol": name, "ir": line.strip()})
            if re.search(r'\b(?:call|invoke)\b.*\s'+SSA+r'\(', line):
                current["indirect_calls"].append(line.strip())
        if re.search(r'\bextractvalue\b.*%swift\.metadata_response\b', line):
            current["response_extracts"].append(line.strip())
        if "getelementptr" in line:
            if re.search(r'i(?:32|64)\s+-1\b', line):
                current["negative_geps"].append(line.strip())
            if re.search(r'value.?witness|%swift\.vwtable', line, re.I):
                current["witness_named_geps"].append(line.strip())
        if line == "}":
            if any(current[k] for k in current if k != "definition"):
                functions.append(current)
            current = None
    return {"metadata_response_definition": re.findall(r'^%swift\.metadata_response\s*=.*$', text, re.M),
            "functions": functions,
            "limitations": "Negative GEPs and indirect calls are candidates only; no dataflow or slot semantics proven."}

if __name__ == "__main__":
    print(json.dumps(inspect(Path(sys.argv[1]).read_text()), indent=2))
