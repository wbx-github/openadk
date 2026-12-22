#!/usr/bin/env bash
# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.
#
# Create a source tarball from a git repository.
#
# $0 <distfile> <name-version> <ref> <url> [<url> ...]
#
#   distfile      absolute path of the .tar.xz or .tar.gz to create
#   name-version  top level directory inside of the tarball
#   ref           commit id (preferred), tag or branch
#   url           repositories, tried in the given order
#
# Only the requested commit is transferred, if the server allows it. A
# full commit id is verified, so any mirror can be used safely.

if [ $# -lt 4 ]; then
	echo >&2 "usage: $0 <distfile> <name-version> <ref> <url> [<url> ...]"
	exit 1
fi

distfile=$1
prefix=$2
ref=$3
shift 3

case $distfile in
*.tar.xz)	compress="xz -T0 -c" ;;
*.tar.gz)	compress="gzip -n -c" ;;
*)
	echo >&2 "==> $0: unsupported archive type: $distfile"
	exit 1
	;;
esac

set -o pipefail
distdir=$(dirname "$distfile")
mkdir -p "$distdir" || exit 1
tmp=$(mktemp -d "$distdir/.fetch-git.XXXXXX") || exit 1
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
repo=$tmp/repo.git

is_commit_id() {
	[[ $1 =~ ^[0-9a-f]{40}$ ]]
}

# print the commit id for $ref, fail if it is not what was asked for
resolve() {
	local id

	id=$(git -C "$repo" rev-parse -q --verify "$1^{commit}") || return 1
	if is_commit_id "$ref" && [[ $id != "$ref" ]]; then
		echo >&2 "==> got commit $id instead of $ref"
		return 1
	fi
	echo "$id"
}

commit=
for url in "$@"; do
	echo "==> Fetching $ref from $url"
	rm -rf "$repo"
	git init -q --bare "$repo" || exit 1
	if git -C "$repo" fetch --progress --no-tags --depth 1 "$url" "$ref"; then
		commit=$(resolve FETCH_HEAD) && break
	fi
	# old or dumb http servers do not hand out single commits
	is_commit_id "$ref" || continue
	echo "==> No shallow fetch possible, fetching all branches"
	if git -C "$repo" fetch --progress "$url" '+refs/heads/*:refs/heads/*'; then
		commit=$(resolve "$ref") && break
	fi
done

if [[ -z $commit ]]; then
	echo >&2 "==> Could not fetch $ref"
	exit 1
fi

echo "==> Creating ${distfile##*/} from commit $commit"
git -C "$repo" archive --format=tar --prefix="$prefix/" "$commit" | \
    $compress > "$tmp/distfile" || exit 1

# the commit id is the checksum, see mk/fetch.mk
touch "$distfile.nohash" && mv -f "$tmp/distfile" "$distfile"
