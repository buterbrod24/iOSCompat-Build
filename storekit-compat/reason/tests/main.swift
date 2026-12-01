import Foundation
let cases: [(String,String?)] = [
 ("{\"transactionReason\":\"RENEWAL\"}","RENEWAL"),
 ("{\"transactionReason\":\"PURCHASE\"}","PURCHASE"),
 ("{\"transactionReason\":\"FUTURE_REASON\"}","FUTURE_REASON"),
 ("{}",nil), ("{\"transactionReason\":null}",nil),
 ("{\"transactionReason\":42}",nil), ("{\"transactionReason\":false}",nil),
 ("{\"transactionReason\":\"\"}",nil), ("[]",nil), ("broken",nil),
 ("{\"transactionReason\":\"renewal\"}","renewal"),
 ("{\"other\":1,\"transactionReason\":\"RENEWAL\"}","RENEWAL")
]
var checks = cases.map { ReasonValue.decode(Data($0.0.utf8))?.rawValue == $0.1 }
checks += [ReasonValue.renewal != .purchase, ReasonValue(rawValue:"RENEWAL") == .renewal, Set([ReasonValue.renewal,.purchase,.renewal]).count == 2]
for (i,ok) in checks.enumerated() { print("\(ok ? "PASS" : "FAIL") \(i+1)") }
print("TOTAL \(checks.filter{$0}.count)/\(checks.count)")
precondition(checks.allSatisfy{$0})
