#!/usr/bin/env bash
# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.
#
# Split the target root directory into a small rescue system for the flash and
# the complete root filesystem for the disk. They are created in the
# directories root.flash and root.disk below the output directory.
#
# make-pivotroot.sh <target dir> <package dir> <output dir> <readelf> \
#	<packages for the rescue system ...>

set -e

die() {
	echo "make-pivotroot: $*" >&2
	exit 1
}

[ $# -ge 5 ] || die "not enough arguments"
target=$1; pkgs=$2; out=$3; readelf=$4
shift 4

[ -d "$target/etc" ] || die "no root filesystem in $target"
[ -d "$pkgs" ] || die "no packages in $pkgs"
[ -n "$out" ] && [ -d "$out" ] || die "no output directory $out"
flash=$out/root.flash
disk=$out/root.disk

tmp=$(mktemp -d)
trap 'rm -rf "${tmp:?}"' EXIT

# newest tarball of a package
tarball() {
	ls -t "$pkgs/$1"_*.tar.gz 2>/dev/null | head -1
}

rm -rf "${out:?}/root.flash" "${out:?}/root.disk"
mkdir -p "$flash" "$disk"

### rescue system
: > "$tmp/own"
: > "$tmp/selected"
installed=
for p in "$@"; do
	t=$(tarball "$p")
	[ -n "$t" ] || continue
	grep -Fqx "$t" "$tmp/selected" && continue
	echo "$t" >> "$tmp/selected"
	installed="$installed $p"
	gzip -dc "$t" | tar -xpf - -C "$flash"
	gzip -dc "$t" | tar -tf - >> "$tmp/own"
done
rm -rf "${flash:?}/usr/lib/pkg"
for p in base-files busybox; do
	case " $installed " in
	*" $p "*) ;;
	*) die "package $p is missing in $pkgs" ;;
	esac
done

# files of packages which are only used on the disk
: > "$tmp/other"
for t in "$pkgs"/*.tar.gz; do
	case ${t##*/} in
	kmod-*|kernel_*) continue ;;
	esac
	grep -Fqx "$t" "$tmp/selected" || gzip -dc "$t" | tar -tf - >> "$tmp/other"
done

# Add everything that was generated or modified after the installation of the
# packages: /etc, /bin/sh, kernel modules and the files from extra/
(cd "$target" && find . ! -type d) > "$tmp/all"
awk -v own="$tmp/own" -v other="$tmp/other" '
	BEGIN {
		while ((getline l < own) > 0) o[l] = 1
		while ((getline l < other) > 0) x[l] = 1
	}
	/^\.\/boot\// || $0 == "./.adk" { next }
	$0 == "./bin/sh" { print; next }
	($0 in o) { if ($0 ~ /^\.\/(etc|root)\//) print; next }
	!($0 in x) { print }
' "$tmp/all" > "$tmp/files"
(cd "$target" && tar -cf - -T "$tmp/files") | tar -xpf - -C "$flash"

# add the shared libraries which are needed
have_lib() {
	[ -e "$flash/lib/$1" ] || [ -L "$flash/lib/$1" ] || \
	    [ -e "$flash/usr/lib/$1" ] || [ -L "$flash/usr/lib/$1" ]
}
new=1
while [ $new -eq 1 ]; do
	new=0
	find "$flash" -type f \( -perm -100 -o -name '*.so*' \) -print0 | \
	    xargs -0 "$readelf" -d 2>/dev/null | \
	    sed -n 's/.*(NEEDED).*\[\(.*\)\].*/\1/p' | sort -u > "$tmp/needed" || true
	[ -s "$tmp/needed" ] || die "$readelf does not work"
	while read -r lib; do
		have_lib "$lib" && continue
		for d in lib usr/lib; do
			f=$lib
			while [ -e "$target/$d/$f" ]; do
				new=1
				mkdir -p "$flash/$d"
				cp -pPR "$target/$d/$f" "$flash/$d/"
				[ -L "$target/$d/$f" ] || break
				f=$(readlink "$target/$d/$f")
				case $f in
				*/*) die "$d/$lib: link to $f is not supported" ;;
				esac
			done
			have_lib "$lib" && break
		done
		have_lib "$lib" || die "library $lib not found"
	done < "$tmp/needed"
done

# check the programs which are needed by preinit
for f in sbin/preinit sbin/init bin/sh bin/mount bin/umount; do
	[ -e "$flash/$f" ] || [ -L "$flash/$f" ] || \
	    die "/$f is missing in the rescue system"
done
for f in findfs pivot_root; do
	[ -n "$(find "$flash" -name $f)" ] || \
	    die "$f is missing in the rescue system"
done
sh=$(readlink "$flash/bin/sh" || true)
[ -z "$sh" ] || [ -e "$flash/bin/$sh" ] || \
	die "/bin/sh is $sh, please add this package to the rescue system"

### root filesystem for the disk
# /etc is writable there, so cfgfs must not be used
grep -v -e '^\./boot/' -e '^\./\.adk$' -e '^\./sbin/preinit$' "$tmp/all" > "$tmp/files"
if [ -e "$target/sbin/cfgfs" ]; then
	grep -v -e '^\./sbin/cfgfs$' -e '^\./sbin/cfgfs\.helper$' \
	    -e '^\./sbin/halt$' -e '^\./sbin/reboot$' -e '^\./sbin/poweroff$' \
	    "$tmp/files" > "$tmp/files2"
	mv "$tmp/files2" "$tmp/files"
fi
(cd "$target" && find . -type d) | while read -r d; do
	case $d in
	.|./boot|./boot/*) continue ;;
	esac
	mkdir -p "$disk/$d"
done
(cd "$target" && tar -cf - -T "$tmp/files") | tar -xpf - -C "$disk"
if [ -e "$target/sbin/cfgfs" ]; then
	for f in halt reboot poweroff; do
		ln -s ../bin/busybox "$disk/sbin/$f"
	done
fi
mkdir -p "$disk/rom" "$disk/lib/modules"
chmod 1777 "$disk/tmp"
if [ -f "$disk/etc/fstab" ]; then
	echo "LABEL=adkswap	none		swap	defaults	0	0" >> "$disk/etc/fstab"
fi
# the root filesystem is always busy, remount it read-only at shutdown
if [ -f "$disk/etc/inittab" ]; then
	sed -e 's#/bin/umount -a$#/bin/umount -a -r#' "$disk/etc/inittab" > "$tmp/inittab"
	cat "$tmp/inittab" > "$disk/etc/inittab"
fi

echo "rescue system in flash:$installed"
