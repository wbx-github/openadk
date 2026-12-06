/*
 * imgsum - print the byte sum of a file as a decimal number.
 *
 * Used by boot_etraxfs to verify the 16-byte ASCII checksum at the
 * end of an Axis fimage (the script subtracts the checksum bytes itself).
 */
#include <stdio.h>

int main(int argc, char **argv)
{
	unsigned char buf[65536];
	unsigned long long sum = 0;
	size_t n, i;
	FILE *f;

	if (argc != 2) {
		fprintf(stderr, "usage: %s <file>\n", argv[0]);
		return 1;
	}
	f = fopen(argv[1], "rb");
	if (!f) {
		perror(argv[1]);
		return 1;
	}
	while ((n = fread(buf, 1, sizeof(buf), f)) > 0)
		for (i = 0; i < n; i++)
			sum += buf[i];
	if (ferror(f)) {
		perror(argv[1]);
		fclose(f);
		return 1;
	}
	fclose(f);
	printf("%llu\n", sum);
	return 0;
}
