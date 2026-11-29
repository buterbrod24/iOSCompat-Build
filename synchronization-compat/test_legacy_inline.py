import unittest
from legacy_inline import is_inline

class InlineTests(unittest.TestCase):
    def test_boundary(self):
        self.assertTrue(is_inline(24,8,True))
        self.assertFalse(is_inline(25,8,True))
    def test_alignment(self):
        self.assertFalse(is_inline(8,16,True))
    def test_take(self):
        self.assertFalse(is_inline(8,8,False))
    def test_empty(self):
        self.assertTrue(is_inline(0,1,True))
    def test_invalid(self):
        with self.assertRaises(ValueError): is_inline(8,3,True)
