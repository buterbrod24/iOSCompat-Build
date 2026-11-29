# Noncopyable source-level cell

Executed locally with Swift 6.2.1 RELEASE x86_64-unknown-linux-gnu, swift-version 6, -Onone and -O. Both runs exited successfully and printed PASS mutation, throw, access after throw, lifetime before take, lifetime after take; PASS array. Initial compilation failed because consuming array inside precondition autoclosure requires reinitializing a capture; moving take outside fixed it. This is ordinary stored-property Swift, not raw-layout _Cell, not thread safe, and not an ABI replacement. iOS 16.2 availability of generated runtime imports is unverified.
