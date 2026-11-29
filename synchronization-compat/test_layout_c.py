"""Cross-check compiled C with the repository Python reference."""
import ctypes as c
import itertools
import pathlib
import subprocess
import tempfile
import unittest
from type_layout import TypeLayout

class L(c.Structure):
    _fields_=[('size',c.c_uint64),('stride',c.c_uint64),('flags',c.c_uint32),('extra',c.c_uint32)]

class CTests(unittest.TestCase):
    def test_matrix(self):
        with tempfile.TemporaryDirectory() as d:
            lib=str(pathlib.Path(d)/'layout.so')
            subprocess.run(['cc','-std=c11','-Wall','-Wextra','-Werror','-shared','-fPIC',str(pathlib.Path(__file__).with_name('layout.c')),'-o',lib],check=True)
            f=c.CDLL(lib).raw_layout
            f.argtypes=[c.POINTER(L),c.c_int64,c.c_uint32,c.POINTER(L)]
            f.restype=c.c_int
            n=0
            for a,s,flags,count,raw in itertools.product((1,2,4,8,16),(0,1,3,8,24),(0,0x100000,0x20000,0x120000),(-1,0,1,3,2**62),range(16)):
                stride=(s+a-1)//a*a
                x=L(s,stride,flags|a-1,9)
                y=L(99,99,99,99)
                status=f(c.byref(x),count,raw,c.byref(y))
                try:
                    ref=TypeLayout(s,stride,flags|a-1,9).raw(count,raw)
                except OverflowError:
                    self.assertEqual(status,2)
                    self.assertEqual((y.size,y.stride,y.flags,y.extra),(99,99,99,99))
                else:
                    self.assertEqual(status,0)
                    self.assertEqual((y.size,y.stride,y.flags,y.extra),(ref.size,ref.stride,ref.flags,ref.extra))
                n+=1
            self.assertEqual(n,8000)
