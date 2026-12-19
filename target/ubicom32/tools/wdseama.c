/*
 * wdseama - create firmware images for the WD My Net N900 (Central)
 *
 * Image layout (as used by the stock firmware and its U-Boot):
 *   SEAMA header: be32 magic 0x5ea3a417, be16 0, be16 metasize,
 *                 be32 size, md5[16] of the data, meta strings
 *   U-Boot legacy multi-file image "WRG-ND14", arch 19 (ubicom32),
 *   LZMA, load/entry 0xc0100000, with
 *     [0] Ultra firmware (LZMA, taken from a stock image)
 *     [1] root filesystem (or a placeholder)
 *     [2] Linux kernel binary (LZMA)
 *
 * Usage:
 *   wdseama -x stock.bin -o ultra.lzma
 *       extract the Ultra firmware (part 0) from a stock image
 *   wdseama -u ultra.lzma -r rootfs.bin -k linux.lzma -s rawsize -o out.bin
 *       create an image; rawsize is the uncompressed kernel size, it is
 *       stored in the LZMA header (xz --format=lzma writes "unknown")
 *
 * This file is part of the OpenADK project. Licensed under the GPLv2.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>
#include <unistd.h>

#define SEAMA_MAGIC	0x5ea3a417
#define IH_MAGIC	0x27051956
#define IMG_NAME	"WRG-ND14"
#define LOAD_ADDR	0xc0100000

static const char meta[] =
	"dev=/dev/mtdblock/1\0type=firmware\0signature=wrgnd14_wd_storage\0"
	"noheader=0\0Router_ver=1.07.16\0";

/* ---- crc32 (IEEE 802.3, as zlib) ---- */
static uint32_t crc32_buf(uint32_t crc, const uint8_t *p, size_t len)
{
	int k;

	crc = ~crc;
	while (len--) {
		crc ^= *p++;
		for (k = 0; k < 8; k++)
			crc = (crc >> 1) ^ (0xedb88320 & -(crc & 1));
	}
	return ~crc;
}

/* ---- md5 (RFC 1321) ---- */
#define F(x, y, z) (((x) & (y)) | (~(x) & (z)))
#define G(x, y, z) (((x) & (z)) | ((y) & ~(z)))
#define H(x, y, z) ((x) ^ (y) ^ (z))
#define I(x, y, z) ((y) ^ ((x) | ~(z)))
#define ROTL(x, c) (((x) << (c)) | ((x) >> (32 - (c))))

static void md5_block(uint32_t h[4], const uint8_t *b)
{
	static const uint32_t K[64] = {
		0xd76aa478, 0xe8c7b756, 0x242070db, 0xc1bdceee, 0xf57c0faf, 0x4787c62a, 0xa8304613, 0xfd469501,
		0x698098d8, 0x8b44f7af, 0xffff5bb1, 0x895cd7be, 0x6b901122, 0xfd987193, 0xa679438e, 0x49b40821,
		0xf61e2562, 0xc040b340, 0x265e5a51, 0xe9b6c7aa, 0xd62f105d, 0x02441453, 0xd8a1e681, 0xe7d3fbc8,
		0x21e1cde6, 0xc33707d6, 0xf4d50d87, 0x455a14ed, 0xa9e3e905, 0xfcefa3f8, 0x676f02d9, 0x8d2a4c8a,
		0xfffa3942, 0x8771f681, 0x6d9d6122, 0xfde5380c, 0xa4beea44, 0x4bdecfa9, 0xf6bb4b60, 0xbebfbc70,
		0x289b7ec6, 0xeaa127fa, 0xd4ef3085, 0x04881d05, 0xd9d4d039, 0xe6db99e5, 0x1fa27cf8, 0xc4ac5665,
		0xf4292244, 0x432aff97, 0xab9423a7, 0xfc93a039, 0x655b59c3, 0x8f0ccc92, 0xffeff47d, 0x85845dd1,
		0x6fa87e4f, 0xfe2ce6e0, 0xa3014314, 0x4e0811a1, 0xf7537e82, 0xbd3af235, 0x2ad7d2bb, 0xeb86d391 };
	static const int R[64] = {
		7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22,
		5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20,
		4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23,
		6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21 };
	uint32_t w[16], a = h[0], bb = h[1], c = h[2], d = h[3], f, t;
	int i, g;

	for (i = 0; i < 16; i++)
		w[i] = b[i * 4] | b[i * 4 + 1] << 8 | b[i * 4 + 2] << 16 | (uint32_t)b[i * 4 + 3] << 24;
	for (i = 0; i < 64; i++) {
		if (i < 16) { f = F(bb, c, d); g = i; }
		else if (i < 32) { f = G(bb, c, d); g = (5 * i + 1) & 15; }
		else if (i < 48) { f = H(bb, c, d); g = (3 * i + 5) & 15; }
		else { f = I(bb, c, d); g = (7 * i) & 15; }
		t = d; d = c; c = bb;
		bb = bb + ROTL(a + f + K[i] + w[g], R[i]);
		a = t;
	}
	h[0] += a; h[1] += bb; h[2] += c; h[3] += d;
}

static void md5(const uint8_t *p, size_t len, uint8_t out[16])
{
	uint32_t h[4] = { 0x67452301, 0xefcdab89, 0x98badcfe, 0x10325476 };
	uint8_t blk[64];
	uint64_t bits = (uint64_t)len * 8;
	size_t i, rem;

	for (i = 0; i + 64 <= len; i += 64)
		md5_block(h, p + i);
	rem = len - i;
	memset(blk, 0, 64);
	memcpy(blk, p + i, rem);
	blk[rem] = 0x80;
	if (rem >= 56) {
		md5_block(h, blk);
		memset(blk, 0, 64);
	}
	for (i = 0; i < 8; i++)
		blk[56 + i] = bits >> (8 * i);
	md5_block(h, blk);
	for (i = 0; i < 16; i++)
		out[i] = h[i / 4] >> (8 * (i % 4));
}

/* ---- helpers ---- */
static void put32(uint8_t *p, uint32_t v)
{
	p[0] = v >> 24; p[1] = v >> 16; p[2] = v >> 8; p[3] = v;
}

static uint32_t get32(const uint8_t *p)
{
	return (uint32_t)p[0] << 24 | p[1] << 16 | p[2] << 8 | p[3];
}

static uint8_t *readfile(const char *name, size_t *len)
{
	FILE *f = fopen(name, "rb");
	uint8_t *buf;
	long n;

	if (!f || fseek(f, 0, SEEK_END) || (n = ftell(f)) < 0) {
		perror(name);
		exit(1);
	}
	rewind(f);
	buf = malloc(n ? n : 1);
	if (!buf || fread(buf, 1, n, f) != (size_t)n) {
		perror(name);
		exit(1);
	}
	fclose(f);
	*len = n;
	return buf;
}

static void writefile(const char *name, const uint8_t *buf, size_t len)
{
	FILE *f = fopen(name, "wb");

	if (!f || fwrite(buf, 1, len, f) != len || fclose(f)) {
		perror(name);
		exit(1);
	}
}

static void usage(void)
{
	fprintf(stderr,
		"usage: wdseama -x stock.bin -o ultra.lzma\n"
		"       wdseama -u ultra.lzma -r rootfs -k linux.lzma -s rawsize -o out.bin\n");
	exit(1);
}

static int extract(const char *in, const char *out)
{
	size_t len, o, p;
	uint8_t *d = readfile(in, &len);
	uint32_t l0;

	if (len < 28 || get32(d) != SEAMA_MAGIC) {
		fprintf(stderr, "%s: no SEAMA image\n", in);
		return 1;
	}
	o = 28 + ((d[6] << 8) | d[7]);
	if (o + 72 > len || get32(d + o) != IH_MAGIC || d[o + 30] != 4) {
		fprintf(stderr, "%s: no multi-file uImage after the SEAMA header\n", in);
		return 1;
	}
	p = o + 64;
	l0 = get32(d + p);
	while (get32(d + p))
		p += 4;
	p += 4;
	if (!l0 || p + l0 > len) {
		fprintf(stderr, "%s: bad part 0\n", in);
		return 1;
	}
	writefile(out, d + p, l0);
	printf("extracted Ultra firmware: %u bytes\n", l0);
	return 0;
}

int main(int argc, char **argv)
{
	const char *x = NULL, *u = NULL, *r = NULL, *k = NULL, *o = NULL;
	unsigned long rawsize = 0;
	uint8_t *part[3], *img, *p;
	size_t plen[3], body, total, metalen;
	int c, i;

	while ((c = getopt(argc, argv, "x:u:r:k:s:o:")) != -1) {
		switch (c) {
		case 'x': x = optarg; break;
		case 'u': u = optarg; break;
		case 'r': r = optarg; break;
		case 'k': k = optarg; break;
		case 's': rawsize = strtoul(optarg, NULL, 0); break;
		case 'o': o = optarg; break;
		default: usage();
		}
	}
	if (x && o)
		return extract(x, o);
	if (!u || !r || !k || !o)
		usage();

	part[0] = readfile(u, &plen[0]);
	part[1] = readfile(r, &plen[1]);
	part[2] = readfile(k, &plen[2]);
	if (plen[2] < 13 || part[2][0] != 0x5d) {
		fprintf(stderr, "%s: not an LZMA (alone) file\n", k);
		return 1;
	}
	if (rawsize)	/* uncompressed size into the LZMA header */
		for (i = 0; i < 8; i++)
			part[2][5 + i] = i < 4 ? (rawsize >> (8 * i)) & 0xff : 0;

	body = 16;	/* 3 lengths + terminator */
	for (i = 0; i < 3; i++)
		body += (plen[i] + 3) & ~3;
	metalen = (sizeof(meta) - 1 + 3) & ~3;
	total = 28 + metalen + 64 + body;
	img = calloc(1, total);
	if (!img)
		return 1;

	/* multi-file image body */
	p = img + 28 + metalen + 64;
	for (i = 0; i < 3; i++)
		put32(p + 4 * i, plen[i]);
	p += 16;
	for (i = 0; i < 3; i++) {
		memcpy(p, part[i], plen[i]);
		p += (plen[i] + 3) & ~3;
	}

	/* uImage header */
	p = img + 28 + metalen;
	put32(p, IH_MAGIC);
	put32(p + 8, time(NULL));
	put32(p + 12, body);
	put32(p + 16, LOAD_ADDR);
	put32(p + 20, LOAD_ADDR);
	put32(p + 24, crc32_buf(0, p + 64, body));
	p[28] = 5;	/* IH_OS_LINUX */
	p[29] = 19;	/* ubicom32 */
	p[30] = 4;	/* IH_TYPE_MULTI */
	p[31] = 3;	/* IH_COMP_LZMA */
	strncpy((char *)p + 32, IMG_NAME, 32);
	put32(p + 4, crc32_buf(0, p, 64));

	/* SEAMA header */
	put32(img, SEAMA_MAGIC);
	img[6] = metalen >> 8;
	img[7] = metalen & 0xff;
	put32(img + 8, 64 + body);
	memcpy(img + 28, meta, sizeof(meta) - 1);
	md5(img + 28 + metalen, 64 + body, img + 12);

	writefile(o, img, total);
	printf("%s: %zu bytes (ultra %zu, rootfs %zu, kernel %zu)\n",
	       o, total, plen[0], plen[1], plen[2]);
	return 0;
}
