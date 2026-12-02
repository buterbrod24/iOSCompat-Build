# Raw-descriptor runtime ABI research, not a signed-descriptor shim

Compare real public Swift type identities, compiler-produced raw descriptors and
witness tables on five legacy runtime entrypoints. The candidate forwards only
explicitly raw descriptor arguments, under separate research names. ARM64e
compilation is deliberately rejected. No signature manipulation, no aliases
under system names, no modifications to third-party apps or system files.
Native Linux Swift 6.2.1 old/new comparison and candidate checks at -O0/-O2
each passed 18/18. These are isolated fixtures, not arbitrary metadata ABI
equivalence. iOS 16.2 tests compare the candidate to genuine old runtime
operations and independent language-level expected values. They do not prove
that a modern third-party caller supplies raw pointers, or that its modern
descriptor layouts are compatible. No real app injection is authorized by
passing the probe.
