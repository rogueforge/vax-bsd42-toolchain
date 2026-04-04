#
# Top-level Makefile for BSD 4.2 PCC VAX cross-toolchain
#
# This Makefile uses only features available in BSD 4.2 make:
# no GNU pattern rules (%), no $(shell), no $(wildcard), no $(patsubst).
#

# Configuration — override DESTDIR on command line if needed
DESTDIR	= .
PREFIX	= vax-bsd42
BIN	= ${DESTDIR}/usr/bin
LIB	= ${DESTDIR}/usr/lib
INC	= ${DESTDIR}/usr/include

# Host compiler flags for building K&R C with modern GCC
HOSTCC	= cc
YACC	= yacc -Wno-yacc -Wno-other -Wno-conflicts-sr
O	= -O
COMPAT	= -std=gnu89 -Wno-int-conversion -Wno-incompatible-pointer-types -Wno-unused-result -Wno-int-to-pointer-cast -Wno-pointer-to-int-cast -Wno-format -Wno-endif-labels -Wno-builtin-declaration-mismatch -Wno-return-type -Wno-implicit-int \
	  -Wno-implicit-function-declaration -fno-strict-aliasing -fwrapv -fcommon

# Cross-toolchain binaries (used for building libraries)
XCC	= ${BIN}/${PREFIX}-cc
XCPP	= ${BIN}/${PREFIX}-cpp
XAS	= ${BIN}/${PREFIX}-as
XLD	= ${BIN}/${PREFIX}-ld
XAR	= ${BIN}/${PREFIX}-ar
XRANLIB	= ${BIN}/${PREFIX}-ranlib

# =====================================================================
# Toolchain
# =====================================================================

all: tools headers libs

dirs:
	mkdir -p ${BIN} ${LIB} ${INC}

tools: dirs simple-tools cpp-tool as-tool c2-tool pcc-tool

# ---------------------------------------------------------------------
# Simple tools (single .c file)
# ---------------------------------------------------------------------

simple-tools:
	${HOSTCC} ${O} ${COMPAT} -Icross -o ${BIN}/${PREFIX}-nm nm/nm.c
	${HOSTCC} ${O} ${COMPAT} -Icross -o ${BIN}/${PREFIX}-size size/size.c
	${HOSTCC} ${O} ${COMPAT} -Icross -o ${BIN}/${PREFIX}-strip strip/strip.c
	${HOSTCC} ${O} ${COMPAT} -Icross -o ${BIN}/${PREFIX}-ld ld/ld.c
	${HOSTCC} ${O} ${COMPAT} -Icross -o ${BIN}/${PREFIX}-ar ar/ar.c
	${HOSTCC} ${O} ${COMPAT} -Icross -o ${BIN}/${PREFIX}-ranlib ranlib/ranlib.c
	${HOSTCC} ${O} ${COMPAT} -o ${BIN}/${PREFIX}-cc cc/cc.c
	${HOSTCC} ${O} ${COMPAT} -o ${BIN}/${PREFIX}-xstr xstr/xstr.c

# ---------------------------------------------------------------------
# cpp (C preprocessor)
# ---------------------------------------------------------------------

CPPFLAGS_CPP = ${O} ${COMPAT} -Dunix=1 -DFLEXNAMES

cpp-tool: cpp/cpy.c
	${HOSTCC} ${CPPFLAGS_CPP} -c -o cpp/cpp.o cpp/cpp.c
	${HOSTCC} ${CPPFLAGS_CPP} -c -o cpp/cpy.o cpp/cpy.c
	${HOSTCC} ${O} ${COMPAT} -o ${BIN}/${PREFIX}-cpp cpp/cpp.o cpp/cpy.o

cpp/cpy.c: cpp/cpy.y
	cd cpp; ${YACC} cpy.y; mv y.tab.c cpy.c

# ---------------------------------------------------------------------
# as (VAX assembler)
# ---------------------------------------------------------------------

ASFLAGS = ${O} ${COMPAT} -DAS -Ias -Icross

AS_SRCS = asscan1 asscan2 asscan3 asscan4 bignum1 bignum2 natof floattab \
	  asparse asexpr asmain assyms asjxxx ascode aspseudo assizetab asio
AS_OBJS = as/asscan1.o as/asscan2.o as/asscan3.o as/asscan4.o \
	  as/bignum1.o as/bignum2.o as/natof.o as/floattab.o \
	  as/asparse.o as/asexpr.o as/asmain.o as/assyms.o \
	  as/asjxxx.o as/ascode.o as/aspseudo.o as/assizetab.o as/asio.o

as-tool: as/astoks.h as/instrs.as ${AS_OBJS}
	${HOSTCC} ${ASFLAGS} -o ${BIN}/${PREFIX}-as ${AS_OBJS}

as/astoks.h: as/astoks.H as/astokfix.awk
	awk -f as/astokfix.awk < as/astoks.H > as/astoks.h

as/instrs.as: as/instrs
	(echo FLAVOR AS; cat as/instrs) | awk -f as/instrs > as/instrs.as

as/aspseudo.o: as/aspseudo.c as/as.h as/astoks.h as/instrs.h as/instrs.as
	${HOSTCC} ${ASFLAGS} -c -o as/aspseudo.o as/aspseudo.c

as/asscan1.o: as/asscan1.c as/astoks.h; ${HOSTCC} ${ASFLAGS} -c -o $@ as/asscan1.c
as/asscan2.o: as/asscan2.c as/astoks.h; ${HOSTCC} ${ASFLAGS} -c -o $@ as/asscan2.c
as/asscan3.o: as/asscan3.c as/astoks.h; ${HOSTCC} ${ASFLAGS} -c -o $@ as/asscan3.c
as/asscan4.o: as/asscan4.c as/astoks.h; ${HOSTCC} ${ASFLAGS} -c -o $@ as/asscan4.c
as/bignum1.o: as/bignum1.c as/astoks.h; ${HOSTCC} ${ASFLAGS} -c -o $@ as/bignum1.c
as/bignum2.o: as/bignum2.c as/astoks.h; ${HOSTCC} ${ASFLAGS} -c -o $@ as/bignum2.c
as/natof.o:   as/natof.c as/astoks.h;   ${HOSTCC} ${ASFLAGS} -c -o $@ as/natof.c
as/floattab.o: as/floattab.c as/astoks.h; ${HOSTCC} ${ASFLAGS} -c -o $@ as/floattab.c
as/asparse.o: as/asparse.c as/astoks.h; ${HOSTCC} ${ASFLAGS} -c -o $@ as/asparse.c
as/asexpr.o:  as/asexpr.c as/astoks.h;  ${HOSTCC} ${ASFLAGS} -c -o $@ as/asexpr.c
as/asmain.o:  as/asmain.c as/astoks.h;  ${HOSTCC} ${ASFLAGS} -c -o $@ as/asmain.c
as/assyms.o:  as/assyms.c as/astoks.h;  ${HOSTCC} ${ASFLAGS} -c -o $@ as/assyms.c
as/asjxxx.o:  as/asjxxx.c as/astoks.h;  ${HOSTCC} ${ASFLAGS} -c -o $@ as/asjxxx.c
as/ascode.o:  as/ascode.c as/astoks.h;  ${HOSTCC} ${ASFLAGS} -c -o $@ as/ascode.c
as/assizetab.o: as/assizetab.c as/astoks.h; ${HOSTCC} ${ASFLAGS} -c -o $@ as/assizetab.c
as/asio.o:    as/asio.c as/astoks.h;    ${HOSTCC} ${ASFLAGS} -c -o $@ as/asio.c

# ---------------------------------------------------------------------
# c2 (VAX peephole optimizer)
# ---------------------------------------------------------------------

C2FLAGS = ${O} ${COMPAT} -DCOPYCODE -DC2

c2-tool: c2/c20.o c2/c21.o c2/c22.o
	${HOSTCC} ${C2FLAGS} -o ${BIN}/${PREFIX}-c2 c2/c20.o c2/c21.o c2/c22.o

c2/instrs.c2: as/instrs
	(echo FLAVOR C2; cat as/instrs) | awk -f as/instrs > c2/instrs.c2

c2/c20.o: c2/c20.c c2/c2.h;			${HOSTCC} ${C2FLAGS} -c -o $@ c2/c20.c
c2/c21.o: c2/c21.c c2/c2.h;			${HOSTCC} ${C2FLAGS} -c -o $@ c2/c21.c
c2/c22.o: c2/c22.c c2/c2.h c2/instrs.c2;	${HOSTCC} ${C2FLAGS} -c -o $@ c2/c22.c

# ---------------------------------------------------------------------
# pcc (Portable C Compiler)
# ---------------------------------------------------------------------

M = mip
PCCFLAGS = ${O} ${COMPAT} -Ipcc -I${M} -DASSTRINGS -DSTABDOT -DLCOMM \
	   -DBUFSTDERR -DFLEXNAMES "-DFIXSTRUCT=outstruct"

PCC_OBJS = pcc/cgram.o pcc/xdefs.o pcc/scan.o pcc/pftn.o pcc/trees.o \
	   pcc/optim.o pcc/reader.o pcc/match.o pcc/allo.o pcc/comm1.o \
	   pcc/code.o pcc/local.o pcc/local2.o pcc/order.o pcc/table.o pcc/stab.o

pcc-tool: ${PCC_OBJS}
	${HOSTCC} -o ${BIN}/${PREFIX}-ccom ${PCC_OBJS}

pcc/cgram.c: ${M}/cgram.y
	cd pcc; ${YACC} ../${M}/cgram.y; mv y.tab.c cgram.c

pcc/cgram.o: pcc/cgram.c;	${HOSTCC} -c ${PCCFLAGS} -o $@ pcc/cgram.c
pcc/xdefs.o: ${M}/xdefs.c;	${HOSTCC} -c ${PCCFLAGS} -o $@ ${M}/xdefs.c
pcc/scan.o:  ${M}/scan.c;	${HOSTCC} -c ${PCCFLAGS} -o $@ ${M}/scan.c
pcc/pftn.o:  ${M}/pftn.c;	${HOSTCC} -c ${PCCFLAGS} -o $@ ${M}/pftn.c
pcc/trees.o: ${M}/trees.c;	${HOSTCC} -c ${PCCFLAGS} -o $@ ${M}/trees.c
pcc/optim.o: ${M}/optim.c;	${HOSTCC} -c ${PCCFLAGS} -o $@ ${M}/optim.c
pcc/reader.o: ${M}/reader.c;	${HOSTCC} -c ${PCCFLAGS} -o $@ ${M}/reader.c
pcc/match.o: ${M}/match.c;	${HOSTCC} -c ${PCCFLAGS} -o $@ ${M}/match.c
pcc/allo.o:  ${M}/allo.c;	${HOSTCC} -c ${PCCFLAGS} -o $@ ${M}/allo.c
pcc/comm1.o: ${M}/comm1.c;	${HOSTCC} -c ${PCCFLAGS} -o $@ ${M}/comm1.c
pcc/code.o:  pcc/code.c;	${HOSTCC} -c ${PCCFLAGS} -o $@ pcc/code.c
pcc/local.o: pcc/local.c;	${HOSTCC} -c ${PCCFLAGS} -o $@ pcc/local.c
pcc/local2.o: pcc/local2.c;	${HOSTCC} -c ${PCCFLAGS} -o $@ pcc/local2.c
pcc/order.o: pcc/order.c;	${HOSTCC} -c ${PCCFLAGS} -o $@ pcc/order.c
pcc/table.o: pcc/table.c;	${HOSTCC} -c ${PCCFLAGS} -o $@ pcc/table.c
pcc/stab.o:  pcc/stab.c;	${HOSTCC} -c ${PCCFLAGS} -o $@ pcc/stab.c

# =====================================================================
# BSD headers
# =====================================================================

STD_HDRS = a.out.h ar.h assert.h ctype.h curses.h dbm.h \
	   disktab.h fcntl.h fstab.h grp.h \
	   lastlog.h math.h memory.h mp.h mtab.h ndbm.h netdb.h \
	   nlist.h pcc.h pwd.h ranlib.h resolv.h \
	   setjmp.h sgtty.h stab.h stdio.h string.h strings.h \
	   struct.h syscall.h sysexits.h time.h ttyent.h \
	   utmp.h varargs.h vfont.h

headers: dirs
	mkdir -p ${INC}/arpa ${INC}/protocols
	for f in ${STD_HDRS}; do cp include/$$f ${INC}/$$f; done
	for f in include/arpa/*.[ih]; do cp $$f ${INC}/arpa/; done
	for f in include/protocols/*.h; do cp $$f ${INC}/protocols/; done
	rm -f ${INC}/errno.h  && ln -s sys/errno.h  ${INC}/errno.h
	rm -f ${INC}/signal.h && ln -s sys/signal.h ${INC}/signal.h
	rm -f ${INC}/syslog.h && ln -s sys/syslog.h ${INC}/syslog.h
	rm -f ${INC}/machine  && ln -s ./vax        ${INC}/machine
	rm -f ${INC}/frame.h  && ln -s machine/frame.h ${INC}/frame.h
	rm -f ${INC}/sys && ln -s ../../sys/h ${INC}/sys
	for d in net netimp netinet netns stand vax vaxif vaxmba vaxuba; do \
		rm -f ${INC}/$$d && ln -s ../../sys/$$d ${INC}/$$d; \
	done

install: all

# =====================================================================
# Libraries (built with the cross-toolchain via shell loops)
# =====================================================================

libs: ${LIB}/libc.a ${LIB}/crt0.o ${LIB}/mcrt0.o ${LIB}/gcrt0.o \
      ${LIB}/libcurses.a ${LIB}/libtermlib.a
# =====================================================================

${LIB}/libcurses.a: tools headers
	mkdir -p libcurses/obj
	for f in addch addstr box clear clrtobot clrtoeol cr_put cr_tty \
		 curses delch deleteln delwin endwin erase getch getstr \
		 initscr insch insertln longname move mvprintw mvscanw mvwin \
		 newwin overlay overwrite printw refresh scanw scroll standout \
		 touchwin tstp unctrl; do \
		${XCC} -O -c libcurses/$$f.c && mv $$f.o libcurses/obj/$$f.o; \
	done
	rm -f $@
	${XAR} cr $@ libcurses/obj/*.o
	${XRANLIB} $@

${LIB}/libtermlib.a: tools headers
	for f in termcap tgoto tputs; do \
		${XCC} -O -DCM_N -DCM_GT -DCM_B -DCM_D -c libtermlib/$$f.c \
			&& mv $$f.o libtermlib/$$f.o; \
	done
	rm -f $@
	${XAR} cr $@ libtermlib/termcap.o libtermlib/tgoto.o libtermlib/tputs.o
	${XRANLIB} $@

${LIB}/libc.a: tools headers
	mkdir -p libc/obj
	for f in alarm atoi atol calloc closedir crypt ctime ctype_ errlst \
		 execvp fstab gcvt getenv getgrent getgrgid getgrnam getlogin \
		 getpass getpwent getpwnam getpwuid getwd initgroups isatty \
		 malloc mktemp nlist opendir perror popen psignal qsort random \
		 readdir regex rindex scandir seekdir setegid seteuid setgid \
		 setrgid setruid setuid siglist signal sleep swab syslog system \
		 telldir time timezone ttyname ttyslot valloc; do \
		${XCC} -O -c libc/gen/$$f.c && mv $$f.o libc/obj/$$f.o; \
	done
	for f in clrerr data doscan exit fdopen fgetc fgets filbuf flsbuf \
		 fopen fprintf fputc fputs freopen fseek ftell getchar gets \
		 getw printf putchar puts putw rdwr rew scanf setbuf setbuffer \
		 sprintf strout ungetc; do \
		${XCC} -O -c libc/stdio/$$f.c && mv $$f.o libc/obj/$$f.o; \
	done
	for f in inet_addr inet_lnaof inet_makeaddr inet_netof inet_network \
		 inet_ntoa; do \
		${XCC} -O -c libc/inet/$$f.c && mv $$f.o libc/obj/$$f.o; \
	done
	for f in gethostbyaddr gethostbyname gethostent getnetbyaddr \
		 getnetbyname getnetent getproto getprotoent getprotoname \
		 getservbyname getservbyport getservent rcmd rexec ruserpass; do \
		${XCC} -O -c libc/net/$$f.c && mv $$f.o libc/obj/$$f.o; \
	done
	for f in ftime getpw gtty nice pause rand stty tell times utime \
		 vlimit vtimes; do \
		${XCC} -O -c libc/compat-4.1/$$f.c && mv $$f.o libc/obj/$$f.o; \
	done
	for f in strcatn strcmpn strcpyn tmpnam; do \
		${XCC} -O -c libc/compat-sys5/$$f.c && mv $$f.o libc/obj/$$f.o; \
	done
	for f in disktab ecvt frexp index rindex strcat strcmp strcpy strlen \
		 strncat strncmp strncpy; do \
		${XCC} -O -c libc/vax/gen/$$f.c && mv $$f.o libc/obj/$$f.o; \
	done
	for f in _setjmp abort abs alloca atof bcmp bcopy bzero fabs ffs \
		 insque ldexp modf nargs remque setjmp udiv urem; do \
		${XCPP} -Ilibc/vax/gen < libc/vax/gen/$$f.s | ${XAS} -o libc/obj/$$f.o; \
	done
	${XCPP} -Ilibc/vax/stdio < libc/vax/stdio/doprnt.s | ${XAS} -o libc/obj/doprnt.o
	for f in Ovadvise Ovfork _exit accept access acct bind brk cerror \
		 chdir chmod chown chroot close connect creat dup dup2 execl \
		 execle exect execv execve fchmod fchown fcntl flock fork fstat \
		 fsync ftruncate getdtablesize getegid geteuid getgid getgroups \
		 gethostid gethostname getitimer getpagesize getpeername getpgrp \
		 getpid getppid getpriority getrlimit getrusage getsockname \
		 getsockopt gettimeofday getuid ioctl kill killpg link listen \
		 lseek lstat mkdir mknod mount open pipe profil ptrace quota \
		 read readlink readv reboot recv recvfrom recvmsg rename rmdir \
		 sbrk select send sendmsg sendto setgroups sethostid sethostname \
		 setitimer setpgrp setpriority setquota setregid setreuid \
		 setrlimit setsockopt settimeofday shutdown sigblock sigpause \
		 sigsetmask sigstack sigvec socket socketpair stat swapon \
		 symlink sync syscall truncate umask umount unlink utimes \
		 vhangup wait wait3 write writev; do \
		${XCPP} -Ilibc/vax/sys < libc/vax/sys/$$f.c | ${XAS} -o libc/obj/sys_$$f.o; \
	done
	rm -f $@
	${XAR} cr $@ libc/obj/*.o
	${XRANLIB} $@

${LIB}/crt0.o: tools headers
	${XCC} -O -c libc/vax/csu/crt0.c && mv crt0.o $@

${LIB}/mcrt0.o: tools headers
	${XCC} -O -DMCRT0 -c libc/vax/csu/crt0.c && mv crt0.o moncrt0.o
	${XCC} -O -S libc/vax/csu/mon.c
	ex - mon.s < libc/vax/csu/mon.ex
	${XAS} -o mon.o mon.s
	${XLD} -x -r -o $@ moncrt0.o mon.o
	rm -f moncrt0.o mon.o mon.s

${LIB}/gcrt0.o: tools headers
	${XCC} -O -DMCRT0 -c libc/vax/csu/crt0.c && mv crt0.o moncrt0.o
	${XCC} -O -S libc/vax/csu/gmon.c
	ex - gmon.s < libc/vax/csu/gmon.ex
	${XAS} -o gmon.o gmon.s
	${XLD} -x -r -o $@ moncrt0.o gmon.o
	rm -f moncrt0.o gmon.o gmon.s

# =====================================================================
# Test
# =====================================================================

test: all
	@echo "=== compile and assemble ==="
	echo 'int x = 42; main() { return x; }' > _test.c
	${XCC} -O -c _test.c
	@echo "=== link ==="
	${XLD} -X ${LIB}/crt0.o _test.o -lc -o _test
	@echo "=== nm ==="
	${BIN}/${PREFIX}-nm _test | grep _main
	@echo "=== size ==="
	${BIN}/${PREFIX}-size _test
	@echo "=== compile 10x (ASLR stability) ==="
	@i=0; while [ $$i -lt 10 ]; do \
		${XCC} -O -c _test.c || { echo "FAIL on iteration $$i"; exit 1; }; \
		i=$$((i + 1)); \
	done
	@echo "=== clean ==="
	rm -f _test.c _test.o _test
	@echo "all tests passed"

# =====================================================================
# Housekeeping
# =====================================================================

clean:
	rm -f cpp/cpp.o cpp/cpy.o cpp/cpy.c
	rm -f as/*.o
	rm -f c2/*.o
	rm -f pcc/*.o pcc/cgram.c
	rm -f libc/obj/*.o libc/crt0.o
	rm -f libcurses/obj/*.o
	rm -f libtermlib/*.o
	rm -f rogue5.2/*.o
	rm -f xstr/strings xstr/xs.c

distclean: clean
	rm -f ${BIN}/${PREFIX}-nm ${BIN}/${PREFIX}-size ${BIN}/${PREFIX}-strip
	rm -f ${BIN}/${PREFIX}-ld ${BIN}/${PREFIX}-ar ${BIN}/${PREFIX}-ranlib
	rm -f ${BIN}/${PREFIX}-cc ${BIN}/${PREFIX}-cpp ${BIN}/${PREFIX}-xstr
	rm -f ${BIN}/${PREFIX}-as ${BIN}/${PREFIX}-c2 ${BIN}/${PREFIX}-ccom
	rm -f ${LIB}/libc.a ${LIB}/libc.a.bak ${LIB}/crt0.o ${LIB}/mcrt0.o ${LIB}/gcrt0.o
	rm -f ${LIB}/libcurses.a ${LIB}/libtermlib.a
	rm -f rogue5.2/rogue
	for f in ${STD_HDRS}; do rm -f ${INC}/$$f; done
	rm -f ${INC}/arpa/ftp.h ${INC}/arpa/inet.h ${INC}/arpa/nameser.h ${INC}/arpa/telnet.h ${INC}/arpa/tftp.h
	rm -f ${INC}/protocols/dumprestore.h ${INC}/protocols/routed.h ${INC}/protocols/rwhod.h ${INC}/protocols/talkd.h ${INC}/protocols/timed.h
	rm -f ${INC}/errno.h ${INC}/signal.h ${INC}/syslog.h ${INC}/frame.h ${INC}/machine ${INC}/sys
	for d in net netimp netinet netns stand vax vaxif vaxmba vaxuba; do \
		rm -f ${INC}/$$d; \
	done
