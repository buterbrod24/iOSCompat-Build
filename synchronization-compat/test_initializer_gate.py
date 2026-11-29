import unittest
from initializer_gate import Evidence, evaluate

class GateTests(unittest.TestCase):
    def test_default_blocked(self):
        self.assertEqual(len(evaluate(Evidence())["missing"]), 6)
    def test_layout_alone(self):
        self.assertEqual(evaluate(Evidence(layout_equal=True))["decision"], "BLOCKED")
    def test_witness_replacement(self):
        e = Evidence(True, True, True, False, True, True)
        self.assertEqual(evaluate(e)["missing"], ["witness_identity_preserved"])
    def test_all_evidence_requires_review(self):
        self.assertEqual(evaluate(Evidence(True, True, True, True, True, True))["decision"], "REVIEW_REQUIRED")
