# Development Notes

## Branches

- **main** — stock BSD 4.2 toolchain with LP64 portability fixes only.
  Stays bug-compatible with the original. No backports or optimizations
  that change code generation.

- **transitional** — experimental branch for rogue 5.4 binary
  reconstruction. BSD 4.3 headers, c2 backports, ghost register
  handling, offstar indexed addressing fix. Not intended for merge
  to main.

## Known Limitations

### ar filename truncation

The BSD 4.2 ar format has a 15-character `ar_name` field. Syscall
wrapper object files with the `sys_` prefix exceed this for long
names (e.g., `sys_getdtablesize.o` → `sys_getdtablesi`). No
collisions occur. This is the same behavior as on original BSD 4.2.

### cc -o flag with -c

The BSD 4.2 cc driver ignores `-o` for `-c` compiles. Output name
is always derived from the source filename. This was fixed in BSD
4.3 (for single-file compiles). Our cc matches stock 4.2 behavior.

### /proc/self/exe path resolution

The cc driver resolves tool paths via `/proc/self/exe`. This is
Linux-specific. On systems without procfs, the tools must be
invoked with a path containing `/` (not bare command name) or the
`usr/bin/` directory must be the expected relative location.

## LP64 Porting Details

All porting changes are minimal and guarded where possible:

- **Hash function** in mip/pftn.c: `i = (int)name` replaced with
  portable hash loop under `#ifdef vax` / `#else`
- **Pointer-holding variables**: changed from `int` to `long` where
  they store pointer values (varargs, tree nodes)
- **Cross-compile headers** in cross/: `nlist_disk` with fixed-size
  fields for reading VAX a.out files on LP64 hosts
- **`#ifdef vax`** guards: VAX inline asm (movc3 etc.) replaced with
  portable C; mktemp vs mkstemp; original hardcoded paths vs
  /proc/self/exe resolution
- **GCC build flags**: `-std=gnu89 -fno-strict-aliasing -fwrapv
  -fcommon` plus warning suppressions for K&R C idioms

## PCC Internals Reference

### Compiler pipeline

```
source.c → cpp → ccom → [c2] → as → source.o → ld → a.out
```

- **ccom** (PCC): C source → VAX assembly. Pass 1 (front-end) in
  mip/ + pcc/local.c + pcc/code.c. Pass 2 (code generator) in
  mip/ + pcc/local2.c + pcc/order.c + pcc/table.c.
- **c2**: peephole optimizer on assembly. Three passes: bmove
  (backward), rmove (forward), bflow (backward dataflow).
- **as**: VAX assembler, two-pass with jump optimization (jxxx).

### Key c2 data structures

- `regs[]` — tracks what each register contains (type + value string)
- `conloc` / `conval` — tracks last known constant stored to memory
- `ccloc` — tracks what set the condition codes
- `uses[]` — backward dataflow: which instruction next uses each register

### Key PCC functions

- `fixclass()` (mip/pftn.c) — decides if `register` declaration is
  honored (calls `cisreg()`)
- `offstar()` (pcc/order.c) — shapes address trees for UNARY MUL
- `oreg2()` (mip/reader.c) — converts UNARY MUL(PLUS(...)) to OREG
  with indexed addressing via `base()` and `offset()` helpers
- `base()` / `offset()` (pcc/local2.c) — recognize register, ICON,
  LS patterns for VAX indexed addressing. `base()` returns 100 for
  ICON-with-name (absolute address, no base register)

## BSD Source Locations

- `~/bsd/4.2/usr/src/` — stock BSD 4.2
- `~/bsd/4.3/usr/src/` — stock BSD 4.3
- `~/bsd/src/old/pcc/c2.vax/SCCS/` — c2 SCCS change history
