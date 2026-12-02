# AsyncStream binary compatibility research
Two original Swift extension methods use the native synchronous continuation
initializer, preserve buffering policy, error and cancellation semantics,
and return actual stream/continuation objects. The isolated stock SDK client
must bind its two imports to our library at the corresponding export addresses.
The probe checks ten behaviors on iOS 16.2. No system libraries modified,
no third-party binaries uploaded. No executor protocol substitution or
isolation check bypass. This is not a YouTube IPA.
