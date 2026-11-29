"""Offline decision gate; never authorizes or executes a metadata mutation."""
from dataclasses import dataclass

@dataclass(frozen=True)
class Evidence:
    runtime_inventory_verified: bool = False
    initializer_available: bool = False
    layout_equal: bool = False
    witness_identity_preserved: bool = False
    ownership_semantics_verified: bool = False
    metadata_publication_verified: bool = False

def evaluate(evidence: Evidence):
    missing = [key for key, value in vars(evidence).items() if value is not True]
    return {"decision": "BLOCKED" if missing else "REVIEW_REQUIRED", "missing": missing}
