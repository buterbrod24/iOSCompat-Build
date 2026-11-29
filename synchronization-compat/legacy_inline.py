def is_inline(size, alignment, takable, pointer_size=8):
    if pointer_size not in (4,8) or size < 0 or alignment <= 0 or alignment & (alignment-1):
        raise ValueError('invalid layout')
    return takable and size <= 3*pointer_size and alignment <= pointer_size
