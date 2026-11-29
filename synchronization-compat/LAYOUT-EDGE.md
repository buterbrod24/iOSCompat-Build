# C11 edge checks

Executed equivalent layout_edge.c locally with Clang 17, -std=c11 -Wall -Wextra -Werror -fsanitize=undefined,address -O2: exit 0, stdout 7/7 PASS, no sanitizer diagnostics. Existing layout.o inspected with llvm-objdump: LC_BUILD_VERSION ios minos 16.2, LC_DYSYMTAB nundefsym 0. Local ld64.lld 17 rejected -platform_version ios 16.2 16.2 with `This version of lld does not support linking for platform iOS`. No dylib generated. This tests the isolated calculator, not actual Swift metadata or device loading.
