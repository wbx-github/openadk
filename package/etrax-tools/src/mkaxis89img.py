#!/usr/bin/env python3
"""
Build an AXIS 89 Device Server (ETRAX FS, 32 MiB NAND) flash image for
"boot_etraxfs -F".

The Axis NAND boot loader (rescue), fwinfo and partition table come from a
"base": either a complete, working Axis NAND fimage, or a boot block file
extracted from one with --extract-bootblock. The kernel and the root
filesystem are replaced with your own files.

Layout of an Axis NAND fimage, as boot_etraxfs reads it:
  [rescue: ptable_img_addr bytes, fwinfo at offset 512]
  [kernel partition: 0x80-byte header (jump + partition table) + zImage]
  [root fs partition] [data partition] [8-byte HWID]
  [16-byte ASCII byte-sum checksum]

Partition table (in the kernel header, at offset 10):
  u16 magic 0xbeef, u16 size, u32 checksum = byte sum of the entries
  entries of 32 bytes: u32 offset (relative to 0x40000), u32 size,
  u32 checksum (byte sum of the partition data; for the kernel without the
  0x80-byte header), u16 type, u16 flags, 16 bytes reserved;
  ends with 0xffffffff (must be the last 4 bytes of the table).
  The 0x80-byte header has room for 3 entries only; the kernel splits the
  cfgfs partition off the end of the last one (see --cfgfs-size).

Boot block file (--extract-bootblock):
  b"AXIS89BB", u32 rescue_len, u32 hdr_len, u32 hwid_len, u32 hwtable_len,
  rescue, kernel header (with the partition table), HWID,
  HW_PARAM table of the base kernel (used for the settings check).
"""
import argparse
import struct
import sys

BLOCK = 0x4000            # NAND erase block (16 KiB)
HDR = 0x80                # jump + partition table in front of the kernel
FLASH_SIZE = 0x2000000    # 32 MiB
PART_BASE = 0x40000       # partition offsets are relative to this
FWINFO_MAGIC = 0xa930ebf3
BB_MAGIC = b"AXIS89BB"
NAMES = ["kernel", "rootfs", "data"]


def die(msg):
    sys.exit("mkaxis89img: error: " + msg)


def pad(data, align=BLOCK):
    size = (len(data) + align - 1) // align * align
    return data + b"\xff" * (size - len(data))


def bsum(data):
    return sum(data) & 0xffffffff


def hwtable_raw(img):
    """HW_PARAM table (magic .. terminating 0) as bytes, or b''."""
    i = img.find(b"HW_PARAM_MAGIC")
    if i < 0:
        return b""
    j = i + 14 + 8                            # magic, text_start, debug port
    while struct.unpack_from("<I", img, j)[0] != 0:
        j += 8
    return img[i:j + 4]


def hwregs(raw):
    regs, j = [], 14 + 8
    while raw and struct.unpack_from("<I", raw, j)[0] != 0:
        regs.append(struct.unpack_from("<II", raw, j))
        j += 8
    return regs


def parse_ptable(hdr):
    magic, size, cksum = struct.unpack_from("<HHI", hdr, 10)
    if magic != 0xbeef:
        die("no partition table in base")
    ents = hdr[18:18 + size]
    if bsum(ents) != cksum:
        die("partition table checksum wrong in base")
    parts = []
    for i in range(0, size, 32):
        off, = struct.unpack_from("<I", ents, i)
        if off == 0xffffffff:
            break
        off, ln, ck, typ, flags = struct.unpack_from("<IIIHH", ents, i)
        parts.append(dict(off=off, len=ln, ck=ck, type=typ, flags=flags))
    return parts


def parse_fimage(img):
    stored = img[-16:]
    if not stored.strip().isdigit():
        die("base image has no ASCII checksum trailer")
    if sum(img[:-16]) != int(stored):
        die("base image checksum wrong")
    if struct.unpack_from("<I", img, 512)[0] != FWINFO_MAGIC:
        die("no fwinfo in base image (not a NAND image?)")
    fw = struct.unpack_from("<11I", img, 512)
    k, media_type = fw[6], fw[7]
    if media_type == 1:
        die("base image is a NOR image")
    hdr = img[k:k + HDR]
    parts = parse_ptable(hdr)
    pos = k
    for p in parts:
        p["data"] = img[pos:pos + p["len"]]
        pos += p["len"]
    hwid = img[pos:-16]
    return dict(rescue=img[:k], hdr=hdr, parts=parts, hwid=hwid,
                hwtable=hwtable_raw(img[k:]))


def parse_bootblock(bb):
    rl, hl, wl, tl = struct.unpack_from("<4I", bb, 8)
    pos = 24
    rescue = bb[pos:pos + rl]; pos += rl
    hdr = bb[pos:pos + hl]; pos += hl
    hwid = bb[pos:pos + wl]; pos += wl
    hwt = bb[pos:pos + tl]; pos += tl
    parts = parse_ptable(hdr)
    for p in parts:
        p["data"] = None                      # no contents in a boot block
    return dict(rescue=rescue, hdr=hdr, parts=parts, hwid=hwid, hwtable=hwt)


def load_base(path):
    data = open(path, "rb").read()
    if data[:8] == BB_MAGIC:
        return parse_bootblock(data)
    return parse_fimage(data)


def write_bootblock(base, path):
    b = base
    out = BB_MAGIC + struct.pack("<4I", len(b["rescue"]), len(b["hdr"]),
                                 len(b["hwid"]), len(b["hwtable"]))
    out += b["rescue"] + b["hdr"] + b["hwid"] + b["hwtable"]
    open(path, "wb").write(out)
    print("written boot block %s (%d bytes)" % (path, len(out)))


def main():
    ap = argparse.ArgumentParser(
        description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--base", required=True,
                    help="working Axis NAND fimage, or a boot block file")
    ap.add_argument("--extract-bootblock", metavar="FILE",
                    help="only write the boot block of --base to FILE")
    ap.add_argument("--kernel", help="zImage (arch/cris/boot/zImage)")
    ap.add_argument("--rootfs", help="root filesystem image (squashfs or jffs2)")
    ap.add_argument("--rootfs-type", type=lambda x: int(x, 0),
                    help="partition type of the root fs (default: keep)")
    ap.add_argument("--rootfs-flags", type=lambda x: int(x, 0),
                    help="partition flags of the root fs (default: keep; bit 0 = "
                         "read-only; a read-only JFFS2-type root makes a "
                         "RAM-booted kernel treat it as a RAM image)")
    ap.add_argument("--merge-data", action="store_true",
                    help="drop the partitions after the root fs, so the root fs "
                         "extends to the end of flash (minus --cfgfs-size); "
                         "use this for a writable (jffs2) root")
    ap.add_argument("--fill-rootfs", action="store_true",
                    help="pad the root fs with 0xff to its full partition size, "
                         "so no stale data from older images stays in it "
                         "(needed for jffs2)")
    ap.add_argument("--erase-data", action="store_true",
                    help="write the whole data partition as erased (slow); "
                         "default: keep its contents (fimage base) or "
                         "erase only its first block (boot block base)")
    ap.add_argument("--cfgfs-size", type=lambda x: int(x, 0), default=0x100000,
                    help="bytes at the end of flash that the kernel splits off as "
                         "the cfgfs partition (CONFIG_ETRAX_NANDFLASH_CFGFS_SIZE); "
                         "never written by this script (default 0x100000)")
    ap.add_argument("-o", "--output")
    a = ap.parse_args()

    base = load_base(a.base)
    if a.cfgfs_size % BLOCK:
        die("--cfgfs-size must be a multiple of 0x%x" % BLOCK)
    if a.extract_bootblock:
        write_bootblock(base, a.extract_bootblock)
        return
    if not a.output:
        die("-o is required")

    parts = base["parts"]
    if len(parts) < 2:
        die("expected at least kernel and root fs partitions")
    if a.merge_data:
        del parts[2:]
    for i, p in enumerate(parts):
        nxt = (parts[i + 1]["off"] if i + 1 < len(parts)
               else FLASH_SIZE - PART_BASE - a.cfgfs_size)
        p["max"] = nxt - p["off"]

    kp, rp = parts[0], parts[1]
    if a.kernel:
        z = open(a.kernel, "rb").read()
        if z[:4] == b"\x7fELF":
            die("kernel is an ELF file, use arch/cris/boot/zImage")
        kp["data"] = pad(base["hdr"] + z)
    if a.rootfs:
        rp["data"] = pad(open(a.rootfs, "rb").read())
        if a.fill_rootfs:
            if len(rp["data"]) > rp["max"]:
                die("rootfs: 0x%x bytes, only 0x%x available" % (len(rp["data"]), rp["max"]))
            rp["data"] += b"\xff" * (rp["max"] - len(rp["data"]))
    if a.rootfs_type is not None:
        rp["type"] = a.rootfs_type
    if a.rootfs_flags is not None:
        rp["flags"] = a.rootfs_flags
    for i, p in enumerate(parts[2:], 2):
        if a.erase_data:
            p["data"] = b"\xff" * p["max"]
        elif p["data"] is None:
            p["data"] = b"\xff" * BLOCK
    for i, p in enumerate(parts):
        if p["data"] is None:
            die("--%s is required with a boot block base" % NAMES[i])
        p["len"] = len(p["data"])
        if p["len"] > p["max"]:
            die("%s: 0x%x bytes, only 0x%x available"
                % (NAMES[i] if i < 3 else "part%d" % (i + 1), p["len"], p["max"]))
        p["ck"] = bsum(p["data"][HDR:] if i == 0 else p["data"])

    ents = b"".join(struct.pack("<IIIHH16x", p["off"], p["len"], p["ck"],
                                p["type"], p["flags"]) for p in parts)
    ents += b"\xff\xff\xff\xff"
    if 18 + len(ents) > HDR:
        die("partition table does not fit")
    hdr = base["hdr"][:10] + struct.pack("<HHI", 0xbeef, len(ents), bsum(ents)) + ents
    kp["data"] = hdr.ljust(HDR, b"\x00") + kp["data"][HDR:]
    kp["ck"] = bsum(kp["data"][HDR:])

    # boot_etraxfs takes the bus/SDRAM settings from the first HW_PARAM
    # table in the image, which is the one in the new kernel.
    if a.kernel and base["hwtable"]:
        old, new = hwregs(base["hwtable"]), hwregs(hwtable_raw(kp["data"]))
        diff = [(r, v, nv) for (r, v), (_, nv) in zip(old, new) if v != nv]
        if diff or len(old) != len(new):
            print("WARNING: HW_PARAM table of the new kernel differs from the base:")
            for r, v, nv in diff:
                print("  0x%08x: base 0x%08x  new 0x%08x" % (r, v, nv))
            print("  rebuild the kernel with the base values before flashing.")

    out = base["rescue"] + b"".join(p["data"] for p in parts) + base["hwid"]
    out += b"%16d" % sum(out)              # full sum, as imgsum prints it
    open(a.output, "wb").write(out)

    print("written %s (%d bytes)" % (a.output, len(out)))
    for i, p in enumerate(parts):
        print("  part%d %-6s flash 0x%07x  len 0x%07x / max 0x%07x  type %d flags %d"
              % (i + 1, NAMES[i] if i < 3 else "", PART_BASE + p["off"],
                 p["len"], p["max"], p["type"], p["flags"]))


if __name__ == "__main__":
    main()
