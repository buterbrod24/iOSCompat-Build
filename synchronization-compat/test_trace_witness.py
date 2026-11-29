import unittest
from trace_witness import trace

class TraceTests(unittest.TestCase):
    def test_destroy(self):
        ir = '''define void @f(ptr %t) {
 %r = call swiftcc %swift.metadata_response @"$s15Synchronization5_CellVMa"(i64 0, ptr %t)
 %m = extractvalue %swift.metadata_response %r, 0
 %p = getelementptr inbounds ptr, ptr %m, i64 -1
 %v = load ptr, ptr %p, align 8
 %s = getelementptr inbounds ptr, ptr %v, i32 1
 %d = load ptr, ptr %s, align 8
 call void %d(ptr %t, ptr %m)
 ret void
}'''
        e=trace(ir)["events"]
        self.assertEqual([(x["kind"],x["slot"]) for x in e],[("slot_load",1),("witness_call",1)])
        self.assertTrue(all(x["origin"]=="_Cell" for x in e))
    def test_unrelated(self):
        self.assertEqual(trace("define void @f(ptr %p) {\n %q = load ptr, ptr %p\n call void %q()\n}\n")["events"],[])
    def test_optimized_size(self):
        ir='''define void @f(ptr %t) {
 %r = tail call swiftcc %swift.metadata_response @"$s15Synchronization5MutexVMa"(i64 0, ptr %t)
 %m = extractvalue %swift.metadata_response %r, 0
 %p = getelementptr inbounds i8, ptr %m, i64 -8
 %v = load ptr, ptr %p, align 8
 %s = getelementptr inbounds i8, ptr %v, i64 64
 %n = load i64, ptr %s, align 8
 ret void
}'''
        e=trace(ir)["events"]
        self.assertEqual(len(e),1)
        self.assertEqual(e[0]["slot"],8)

if __name__=="__main__":
    unittest.main()
