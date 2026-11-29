import unittest
from inspect_ir import inspect

class InventoryTests(unittest.TestCase):
    def test_declaration_is_not_call(self):
        r = inspect('declare swiftcc %swift.metadata_response @"$s15Synchronization5MutexVMa"(i64, ptr)\n')
        self.assertEqual(r["functions"], [])
    def test_call_and_candidates(self):
        r = inspect('''%swift.metadata_response = type { ptr, i64 }
define void @test(ptr %t) {
  %r = call swiftcc %swift.metadata_response @"$s15Synchronization5MutexVMa"(i64 0, ptr %t)
  %m = extractvalue %swift.metadata_response %r, 0
  %p = getelementptr ptr, ptr %m, i64 -1
  %q = load ptr, ptr %p
  call void %q(ptr %t)
  ret void
}
''')
        f = r["functions"][0]
        self.assertEqual(len(f["accessor_calls"]), 1)
        self.assertEqual(len(f["response_extracts"]), 1)
        self.assertEqual(len(f["negative_geps"]), 1)
        self.assertEqual(len(f["indirect_calls"]), 1)
    def test_unrelated_call(self):
        r = inspect('define void @test() {\n call void @other()\n ret void\n}\n')
        self.assertEqual(r["functions"], [])

if __name__ == "__main__":
    unittest.main()
