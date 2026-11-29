import unittest
from raw_flags_model import *

class FlagTests(unittest.TestCase):
    def test_small_scalar(self):
        a,b=compare_flags(0,1,0,0)
        self.assertEqual(a,b)
    def test_large_scalar(self):
        self.assertEqual(differences(*compare_flags(7,8,0,0)),["inline"])
    def test_move(self):
        self.assertEqual(differences(*compare_flags(0,1,NON_TAKABLE,2)),["take"])
    def test_borrow(self):
        self.assertEqual(differences(*compare_flags(0,1,0,4)),["borrow"])
    def test_nonpod(self):
        self.assertEqual(differences(*compare_flags(0,1,0,8)),["POD"])
    def test_like_noninline(self):
        self.assertEqual(differences(*compare_flags(0,1,NON_INLINE,0)),["inline"])
    def test_unknown(self):
        with self.assertRaises(ValueError): compare_flags(0,1,0,16)

if __name__=="__main__": unittest.main()
