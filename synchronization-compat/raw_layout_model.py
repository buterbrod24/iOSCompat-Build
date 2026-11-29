"""Pure arithmetic comparison; no metadata access or runtime calls."""
from dataclasses import dataclass

@dataclass(frozen=True)
class Layout:
    size: int
    stride: int
    alignment: int

def old_layout(like: Layout, count: int) -> Layout:
    if not -(2**31) <= count < 2**31:
        raise ValueError("outside signed 32-bit count")
    return Layout(like.stride * count, like.stride * count, like.alignment) if count >= 0 else like

def new_layout(like: Layout, count: int, array: bool) -> Layout:
    if not -(2**63) <= count < 2**63:
        raise ValueError("outside signed 64-bit count")
    return Layout(like.stride * max(count, 0), like.stride * max(count, 0), like.alignment) if array else like

def equivalent_dimensions(like: Layout, count: int, array: bool) -> bool:
    # Not semantic equivalence: flags, witnesses, overflow and target ABI are excluded.
    try:
        return old_layout(like, count) == new_layout(like, count, array)
    except ValueError:
        return False
