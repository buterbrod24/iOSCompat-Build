import unittest

def translate(count, flags):
    if flags < 0 or flags & ~15: raise ValueError('unknown flags')
    if not flags & 1: return -1
    count = max(0,count)
    if count > 2147483647: raise OverflowError('count')
    return count

class Tests(unittest.TestCase):
    def test_scalar(self): self.assertEqual(translate(0,0),-1)
    def test_array(self): self.assertEqual(translate(7,1),7)
    def test_negative(self): self.assertEqual(translate(-7,1),0)
    def test_wide(self):
        with self.assertRaises(OverflowError): translate(2**31,1)
    def test_unknown(self):
        with self.assertRaises(ValueError): translate(0,16)
if __name__=='__main__': unittest.main()
