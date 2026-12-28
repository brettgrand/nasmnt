#!/bin/sh
# Install nasmnt, from a clone or straight from GitHub:
#   ./install.sh [--uninstall]
#   curl -fsSL https://raw.githubusercontent.com/brettgrand/nasmnt/v1.0.0/install.sh | sh
#
# Environment:
#   PREFIX          install under $PREFIX/bin, default is ~/.local
#   NASMNT_VERSION  tag or branch to download, ignored when run from a clone
set -eu

REPO=brettgrand/nasmnt
VERSION=${NASMNT_VERSION:-v1.0.0}

usage() {
    echo "usage: install.sh [--uninstall]"
    echo "Set PREFIX to change the location, default is ~/.local"
}

die() {
    echo "install.sh: $*" >&2
    exit 1
}

# is $1 a symlink that we would have made?
is_our_link() {
    [ -L "$1" ] && [ "$(readlink "$1")" = nasmnt ]
}

fetch() {
    url="https://raw.githubusercontent.com/$REPO/$VERSION/nasmnt"
    echo "downloading $url"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL -o "$1" "$url" || die "download failed"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$1" "$url" || die "download failed"
    else
        die "need curl or wget to download nasmnt"
    fi
}

do_install() {
    command -v bash >/dev/null 2>&1 || die "nasmnt needs bash"

    tmp=$(mktemp)
    trap 'rm -f "$tmp"' EXIT

    # when piped into sh, $0 is the shell rather than this file
    src=$(dirname "$0")/nasmnt
    if [ "$(basename "$0")" = install.sh ] && [ -f "$src" ]; then
        cp "$src" "$tmp"
    else
        fetch "$tmp"
    fi
    bash -n "$tmp" || die "nasmnt is not a valid script, not installing"

    mkdir -p "$BINDIR"
    install -m 755 "$tmp" "$BINDIR/nasmnt"
    echo "installed $BINDIR/nasmnt"

    if is_our_link "$BINDIR/nasumnt"; then
        :
    elif [ -e "$BINDIR/nasumnt" ] || [ -L "$BINDIR/nasumnt" ]; then
        echo "warning: $BINDIR/nasumnt already exists, leaving it alone" >&2
    else
        ln -s nasmnt "$BINDIR/nasumnt"
        echo "installed $BINDIR/nasumnt"
    fi

    # often in sbin, which may not be on a user's PATH
    if ! PATH="$PATH:/usr/sbin:/sbin" command -v mount.cifs >/dev/null 2>&1; then
        echo "warning: mount.cifs not found, install your distro's cifs-utils package" >&2
    fi

    found=$(command -v nasmnt || true)
    if [ -z "$found" ]; then
        echo "warning: $BINDIR is not on your PATH" >&2
    elif [ "$found" != "$BINDIR/nasmnt" ]; then
        echo "warning: $found comes first on your PATH and will be run instead" >&2
    fi
}

do_uninstall() {
    if is_our_link "$BINDIR/nasumnt"; then
        rm -f "$BINDIR/nasumnt"
        echo "removed $BINDIR/nasumnt"
    fi
    if [ -f "$BINDIR/nasmnt" ]; then
        rm -f "$BINDIR/nasmnt"
        echo "removed $BINDIR/nasmnt"
    else
        echo "nasmnt is not installed in $BINDIR"
    fi
    echo "any ~/.nasmnt and credentials files have been left in place"
}

# everything runs from here, so a partial download does nothing
main() {
    PREFIX=${PREFIX:-$HOME/.local}
    BINDIR=$PREFIX/bin
    case "${1:-}" in
        "") do_install ;;
        --uninstall) do_uninstall ;;
        -h|--help) usage ;;
        *) usage >&2; exit 1 ;;
    esac
}

main "$@"
