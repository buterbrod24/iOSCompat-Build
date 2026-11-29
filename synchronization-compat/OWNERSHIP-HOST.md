# Native ownership host results

Swift 6.2.1 RELEASE, x86_64-unknown-linux-gnu, language mode 6. Reproduced OwnershipMeasure.swift from 9bd9e6c with equivalent formatting. Both -Onone and -O compiled and executed successfully, TOTAL 7/7 each. Initial value, mutation, alive while locked, exception propagated, lock released after exception, no premature destruction, exactly one destruction after scope: PASS in both configurations.

The local Synchronization.swiftinterface declares _Cell as frozen, rawLayout(like: Value), noncopyable, using addressOfRawLayout and initialize/deinitialize. Mutex is frozen, staticExclusiveOnly, noncopyable and contains a handle and cell. The Linux dynamic library exports the Mutex and _Cell metadata accessors and nominal descriptors (suffixes Ma and Mn). This is modern Linux reference evidence only; no iOS runtime behavior or witness-table layout has been proven.
