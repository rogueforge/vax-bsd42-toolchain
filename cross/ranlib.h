/*	ranlib.h	4.1	83/05/03	*/
/*
 * Cross-compile version: off_t -> int32_t to match on-disk sizes.
 * Union retained for in-memory use by ld.
 */

#define	RANLIB_DISK_SIZE	8	/* on-disk: 4 (strx) + 4 (off) */

/*
 * Structure of the __.SYMDEF table of contents for an archive.
 * __.SYMDEF begins with a word giving the number of ranlib structures
 * which immediately follow, and then continues with a string
 * table consisting of a word giving the number of bytes of strings
 * which follow and then the strings themselves.
 * The ran_strx fields index the string table whose first byte is numbered 0.
 */
struct	ranlib {
	union {
		int32_t	ran_strx;	/* string table index of */
		char	*ran_name;	/* symbol defined by */
	} ran_un;
	int32_t	ran_off;		/* library member at this offset */
};
