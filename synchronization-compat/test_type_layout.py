import unittest
from type_layout import TypeLayout

class Tests(unittest.TestCase):
    def test_record(self):
        t=TypeLayout(9,16,7,0)
        self.assertEqual(len(t.encode()),24)
        self.assertEqual(TypeLayout.decode(t.encode()),t)
    def test_scalar(self):
        t=TypeLayout(9,16,7,0).raw(0,0)
        self.assertEqual((t.size,t.stride,t.flags),(9,16,0x1820007))
    def test_array(self):
        self.assertEqual(TypeLayout(9,16,7,0).raw(3,1).size,48)
    def test_negative_array(self):
        self.assertEqual(TypeLayout(9,16,7,0).raw(-1,1).size,0)
    def test_overflow(self):
        with self.assertRaises(OverflowError): TypeLayout(8,8,7,0).raw(2**62,1)
    def test_invalid_alignment(self):
        with self.assertRaises(ValueError): TypeLayout(8,8,2,0)
    def test_unknown_flags(self):
        with self.assertRaises(ValueError): TypeLayout(8,8,7,0).raw(0,16)
    def test_extra(self):
        self.assertEqual(TypeLayout(8,8,7,9).raw(0,0).extra,9)
