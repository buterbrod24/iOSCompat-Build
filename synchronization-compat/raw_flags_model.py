"""Model upstream flag construction only; never accesses runtime memory."""
NON_POD=0x10000
NON_INLINE=0x20000
NON_TAKABLE=0x100000
NON_COPYABLE=0x800000
NON_BORROWABLE=0x1000000

def compare_flags(alignment_mask, size, like_flags, raw_flags):
    if alignment_mask not in (0,1,3,7,15,31,63,127,255):
        raise ValueError("invalid alignment")
    if size < 0 or raw_flags < 0 or raw_flags & ~15:
        raise ValueError("invalid layout")
    old=alignment_mask | NON_COPYABLE | NON_BORROWABLE
    new=alignment_mask | NON_COPYABLE
    if raw_flags & 2 and like_flags & NON_TAKABLE:
        new |= NON_TAKABLE
    if not raw_flags & 4:
        new |= NON_BORROWABLE
    if raw_flags & 8:
        new |= NON_POD
    # Match the literal upstream comparison, not a guessed byte capacity.
    if size > 3 or like_flags & NON_INLINE:
        new |= NON_INLINE
    return old,new

def differences(old,new):
    return [name for name,bit in (
        ("POD",NON_POD),("inline",NON_INLINE),("take",NON_TAKABLE),
        ("copy",NON_COPYABLE),("borrow",NON_BORROWABLE)) if (old ^ new)&bit]
