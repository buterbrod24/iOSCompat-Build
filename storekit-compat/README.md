# StoreKit subscription status compatibility candidate

Original implementation using public legacy StoreKit APIs. The modern SDK declares
Transaction.subscriptionStatus as back-deployed before iOS 17; the older SDK
provides subscriptionGroupID, originalID and SubscriptionInfo.status(for:).
The candidate returns real statuses and preserves verification state. It does
not grant entitlements, alter receipts, or replace purchase validation.

First build gate: ARM64 iOS 16.2, exact getter and async function descriptor
exports, inspect candidate and independently compiled modern-client LLVM IR.
This is not yet a full binary ABI proof, a device test, or a supported app patch.
Other missing StoreKit APIs (Transaction.Reason and renewalDate) are not
implemented. No third-party app binaries or personal crash reports are included.
