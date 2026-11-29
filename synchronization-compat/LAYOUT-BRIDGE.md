# C/Swift bridge

Local Linux host: compiled layout.c and LayoutProbe.c with clang -std=c11 -Wall -Wextra -Werror, then swiftc -parse-as-library -import-objc-header LayoutProbe.h LayoutHost.swift host-layout.o host-probe.o. Executable printed MASK 127 / 127 and exited successfully. Cross-compiled LayoutProbe.c using clang -target arm64-apple-ios16.2 -ffreestanding -O2 -Wall -Wextra -Werror; file identifies Mach-O 64-bit arm64. Archived with layout.o. No Apple SDK, iOS executable, or device execution verified. This is a calculator test, not a runtime metadata initializer.
