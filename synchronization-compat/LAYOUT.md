# Native layout evidence

Actually executed with Swift 6.2.1 RELEASE on x86_64-unknown-linux-gnu. Tuples are size,stride,alignment in bytes.

```
UInt8 value=1,1,1 mutex=5,8,4
UInt32 value=4,4,4 mutex=8,8,4
UInt64 value=8,8,8 mutex=16,16,8
Pair value=9,16,8 mutex=17,24,8
Empty value=0,1,1 mutex=4,4,4
String value=16,16,8 mutex=24,24,8
Optional<AnyObject> value=8,8,8 mutex=16,16,8
handle=4,4,4
```

The local Swift interface shows `_Cell<Value>` uses `@_rawLayout(like: Value)` and noncopyable storage; the Linux handle uses Atomic<UInt32>. This is not Darwin layout evidence. No private metadata fabricated; no proof of value witness table compatibility or noncopyable ABI support on iOS 16.2. Compare with native modern Darwin before proposing a binary adapter.
