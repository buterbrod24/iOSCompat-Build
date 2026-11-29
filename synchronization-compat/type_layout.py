"""Offline 64-bit TypeLayout record; never reads or writes runtime metadata."""
from dataclasses import dataclass
import struct

MAX_WORD = (1 << 64) - 1
RECORD = struct.Struct('<QQII')

@dataclass(frozen=True)
class TypeLayout:
    size: int
    stride: int
    flags: int
    extra: int

    def __post_init__(self):
        if not (0 <= self.size <= self.stride <= MAX_WORD):
            raise ValueError('invalid dimensions')
        if not (0 <= self.flags <= 0xffffffff and 0 <= self.extra <= 0x7fffffff):
            raise ValueError('invalid flags or extra inhabitants')
        a = (self.flags & 255) + 1
        if a & (a-1) or self.stride % a:
            raise ValueError('invalid alignment')

    def encode(self):
        return RECORD.pack(self.size, self.stride, self.flags, self.extra)

    @classmethod
    def decode(cls, data):
        return cls(*RECORD.unpack(data))

    def raw(self, count, raw_flags):
        if not -(1<<63) <= count < (1<<63) or not 0 <= raw_flags <= 15:
            raise ValueError('invalid raw operands')
        size, stride = self.size, self.stride
        if raw_flags & 1:
            size = stride = self.stride * max(count, 0)
            if size > MAX_WORD:
                raise OverflowError('raw layout overflow')
        flags = (self.flags & 255) | 0x800000
        if raw_flags & 2 and self.flags & 0x100000: flags |= 0x100000
        if not raw_flags & 4: flags |= 0x1000000
        if raw_flags & 8: flags |= 0x10000
        if size > 3 or self.flags & 0x20000: flags |= 0x20000
        return TypeLayout(size, stride, flags, self.extra)
