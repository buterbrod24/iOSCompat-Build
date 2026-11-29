import unittest
from raw_layout_model import Layout, equivalent_dimensions

class LayoutTests(unittest.TestCase):
    def test_scalar(self):
        self.assertTrue(equivalent_dimensions(Layout(9,16,8), -1, False))
    def test_array(self):
        self.assertTrue(equivalent_dimensions(Layout(9,16,8), 3, True))
    def test_negative_array(self):
        self.assertFalse(equivalent_dimensions(Layout(9,16,8), -1, True))
    def test_scalar_positive_count(self):
        self.assertFalse(equivalent_dimensions(Layout(9,16,8), 1, False))
    def test_wide_count(self):
        self.assertFalse(equivalent_dimensions(Layout(9,16,8), 2**31, True))
