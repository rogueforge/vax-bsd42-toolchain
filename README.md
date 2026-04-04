# vax-bsd42-toolchain

A complete BSD 4.2 PCC (Portable C Compiler) cross-toolchain for the
VAX, built and run on modern 64-bit Linux.

This is the original BSD 4.2 toolchain source from 1983, ported to
compile with GCC on LP64 hosts while remaining compatible with the
original VAX BSD system. All porting changes are either safe on both
platforms or guarded with `#ifdef vax`. Linux-specific features
(e.g. `/proc/self/exe` for path resolution) are guarded with
`#ifdef vax` and compile out on VAX, where the original hardcoded
paths are used instead.

## What's included

**Compiler toolchain:**
- `vax-bsd42-cc` — C compiler driver
- `vax-bsd42-cpp` — C preprocessor
- `vax-bsd42-ccom` — PCC compiler proper (C to VAX assembly)
- `vax-bsd42-c2` — peephole optimizer
- `vax-bsd42-as` — VAX assembler
- `vax-bsd42-ld` — link editor

**Binary utilities:**
- `vax-bsd42-nm` — symbol table lister
- `vax-bsd42-size` — section size reporter
- `vax-bsd42-strip` — symbol table stripper
- `vax-bsd42-ar` — archive manager
- `vax-bsd42-ranlib` — archive index generator
- `vax-bsd42-xstr` — string extractor

**Libraries (cross-compiled for VAX):**
- `libc.a` — BSD C library with VAX syscall wrappers
- `libcurses.a` — BSD curses library
- `libtermlib.a` — BSD termcap library
- `crt0.o` — C runtime startup
- `mcrt0.o` — profiling startup (prof)
- `gcrt0.o` — profiling startup (gprof)

**Headers:**
- Complete BSD 4.2 `/usr/include` tree

## Building

Requires GCC (or compatible), yacc (or bison), awk, ex, and make.

```sh
make all      # build everything: tools, headers, and libraries
make tools    # build just the toolchain into usr/bin/
make headers  # install BSD headers to usr/include/
make libs     # cross-compile libc, libcurses, libtermlib into usr/lib/
```

Dependencies are handled automatically: `make libs` will build
the tools and headers first if needed.

To add the tools to your PATH:

```sh
export PATH="$(pwd)/usr/bin:$PATH"
```

## Usage

Compile a C program to a VAX a.out binary:

```sh
usr/bin/vax-bsd42-cc -O -c hello.c        # compile
usr/bin/vax-bsd42-ld -X usr/lib/crt0.o hello.o -lc -o hello  # link
```

Or let the driver handle it:

```sh
usr/bin/vax-bsd42-cc -O hello.c -o hello
```

Examine VAX binaries:

```sh
usr/bin/vax-bsd42-nm hello
usr/bin/vax-bsd42-size hello
```

## Source layout

```
cc/         C compiler driver
cpp/        C preprocessor
mip/        PCC machine-independent part
pcc/        PCC VAX-dependent part (code generation, tables)
c2/         peephole optimizer
as/         VAX assembler
ld/         link editor
nm/         symbol table lister
size/       section size reporter
strip/      symbol table stripper
ar/         archive manager
ranlib/     archive index generator
xstr/       string extractor
cross/      cross-compile headers (a.out.h, stab.h, ranlib.h)
include/    BSD 4.2 user include files
sys/        BSD 4.2 kernel headers
libc/       BSD C library source
libcurses/  BSD curses library source
libtermlib/ BSD termcap library source
```

## Porting approach

The toolchain was ported with minimal changes to the original source.
Fixes fall into these categories:

1. **Bug fixes** — pre-existing bugs latent on VAX (off-by-one errors,
   type mismatches)
2. **POSIX yacc** — `%term` to `%token`, `={` to `{` (compatible with
   both old and new yacc)
3. **Namespace conflicts** — renamed `select`, `getline`, `round` etc.
   to avoid POSIX/glibc collisions
4. **LP64 pointer truncation** — `int` to `long` for variables and
   parameters that hold pointers (safe on VAX where int == long)
5. **LP64 struct sizes** — cross-compile headers with `int32_t` types;
   `nlist_disk` struct for I/O; `#ifdef vax` where needed
6. **VAX asm** — portable C replacements for `movc3`, `movc5`, `cvtfd`
   etc., guarded with `#ifdef vax`
7. **GCC compatibility** — anonymous struct unions, `fileno()`,
   forward declarations, `mkstemp`
8. **Relative paths** — tools find each other via `/proc/self/exe`
   with fallback to original BSD paths

## Origin

Based on the BSD 4.2 source distribution (1983) for the VAX.
The PCC compiler was originally written by S. C. Johnson at Bell Labs.

## License

This software is derived from the 4.2BSD release. See the LICENSE file.
