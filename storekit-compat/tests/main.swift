import Foundation
let tests: [(String, Double?)] = [
 ("{\"renewalDate\":1735689600123}", 1735689600.123),
 ("{\"renewalDate\":0}", 0),
 ("{\"renewalDate\":-1000}", -1),
 ("{\"renewalDate\":null}", nil),
 ("{}", nil),
 ("{\"renewalDate\":true}", nil),
 ("{\"renewalDate\":\"1735689600000\"}", nil),
 ("{\"renewalDate\":1.25}", nil),
 ("{\"renewalDate\":9223372036854775808}", nil),
 ("not json", nil),
 ("[]", nil),
 ("{\"other\":1,\"renewalDate\":1234}", 1.234)
]
var passed = 0
for (i, t) in tests.enumerated() {
 let result = RenewalPayload.date(from: Data(t.0.utf8))?.timeIntervalSince1970
 let ok: Bool
 switch (result, t.1) {
 case (nil,nil): ok = true
 case let (a?,b?): ok = abs(a-b) < 0.000001
 default: ok = false
 }
 print("\(ok ? "PASS" : "FAIL") \(i+1)")
 if ok { passed += 1 }
}
print("TOTAL \(passed)/\(tests.count)")
precondition(passed == tests.count)
