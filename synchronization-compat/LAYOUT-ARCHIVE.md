# Static layout calculator archive

Local verification: llvm-ar rcs libiOSCompatLayout.a layout.o succeeded; archive contains layout.o. llvm-objdump reports ARM64 iOS minos 16.2, _raw_layout, nundefsym 0. Clang 17 rebuilt edge.c with ASan/UBSan and printed 7/7 PASS. ld64.lld again rejected iOS platform linking. Archive SHA256: 2282c73a182def20f79154f75c52db7668d9cc90d2dc4e76b228bfa5cc400255. Apple CI now archives optimized object too. CI not verified. Static library is a calculator, not a Synchronization replacement or installable app; no device execution.
