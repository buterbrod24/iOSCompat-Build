import unittest
from witness_policy import replacement_policy, REQUIRED

class PolicyTests(unittest.TestCase):
    def test_specialized(self):
        for n in (1,2,4,8,16,32,64):
            self.assertEqual(replacement_policy(n,n-1,0,True,True), ('specialized_pod',REQUIRED))
    def test_extra_inhabitants(self):
        self.assertEqual(replacement_policy(8,7,1,True,True), ('generic_pod',REQUIRED[:6]))
    def test_uncommon_size(self):
        self.assertEqual(replacement_policy(17,7,0,True,True), ('generic_pod',REQUIRED[:6]))
    def test_take_only(self):
        self.assertEqual(replacement_policy(16,7,0,False,True), ('take_only',('initializeWithTake',)))
    def test_preserve(self):
        self.assertEqual(replacement_policy(16,7,0,False,False), ('preserve',()))
    def test_invalid(self):
        with self.assertRaises(ValueError): replacement_policy(8,2,0,True,True)
