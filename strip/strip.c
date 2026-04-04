#ifndef lint
static char *sccsid = "@(#)strip.c	4.5 (Berkeley) 7/6/83";
#endif

#include "a.out.h"
#include <signal.h>
#include <stdio.h>
#include <fcntl.h>
#include <unistd.h>

#define VAX_PAGESIZE	1024

struct	exec head;
int	status;

main(argc, argv)
	char *argv[];
{
	register i;

	signal(SIGHUP, SIG_IGN);
	signal(SIGINT, SIG_IGN);
	signal(SIGQUIT, SIG_IGN);
	for (i = 1; i < argc; i++) {
		strip(argv[i]);
		if (status > 1)
			break;
	}
	exit(status);
}

strip(name)
	char *name;
{
	register f;
	long size;

	f = open(name, O_RDWR);
	if (f < 0) {
		fprintf(stderr, "strip: "); perror(name);
		status = 1;
		goto out;
	}
	if (read(f, (char *)&head, sizeof (head)) < 0 || N_BADMAG(head)) {
		fprintf(stderr, "strip: %s not in a.out format\n", name);
		status = 1;
		goto out;
	}
	if (head.a_syms == 0) {
		fprintf(stderr, "strip: %s already stripped\n", name);
		goto out;
	}
	/* keep text + data + relocation entries, remove symbols + strings */
	size = (long)head.a_text + head.a_data + head.a_trsize + head.a_drsize;
	head.a_syms = 0;
	if (head.a_magic == ZMAGIC)
		size += VAX_PAGESIZE - sizeof (head);
	if (ftruncate(f, size + sizeof (head)) < 0) {
		fprintf(stderr, "strip: "); perror(name);
		status = 1;
		goto out;
	}
	(void) lseek(f, (long)0, SEEK_SET);
	(void) write(f, (char *)&head, sizeof (head));
out:
	close(f);
}
