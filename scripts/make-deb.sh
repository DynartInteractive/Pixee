#!/usr/bin/env bash
# ===========================================================================
#  make-deb.sh  --  Build a .deb of Pixee that uses the distro's own Qt 6.
#
#  Produces
#      <repo>/dist/pixee_<ver>_<arch>.deb      <ver> from VERSION.txt
#
#  This is a binary package for manual download and install
#  (`sudo apt install ./pixee_<ver>_<arch>.deb`), not a Debian source package:
#  there is no debian/ tree and nothing here is meant for a PPA or the Debian
#  archive. Unlike make-portable.sh it bundles no Qt -- the package depends on
#  the system's Qt 6 libraries, so it is ~1 MB and gets Qt security updates
#  from the distro. The price is that it only installs on a release whose Qt
#  and glibc are at least as new as the build machine's: build on the OLDEST
#  release you want to support (Ubuntu 24.04 / Mint 22 covers Debian 13 too).
#
#  Usage:
#      scripts/make-deb.sh [options]
#
#      --qmake=PATH        qmake to build with (default: $PIXEE_QMAKE, then
#                          qmake6, then qmake -- must be the distro's Qt 6)
#      --jobs=N            parallel make jobs (default: all cores)
#      --maintainer=TEXT   Maintainer field, "Name <email>" (default:
#                          $PIXEE_DEB_MAINTAINER, then "Dynart Interactive")
#      --keep-work         keep the intermediate build dir for debugging
#      -h, --help          this text
#
#  The file layout is not decided here: the script runs Pixee.pro's own
#  `make install` with PREFIX=/usr into a staging root, so the .deb, the
#  Flatpak and a hand-run `make install` all place the same files.
#
#  AVIF, HEIC and PSD have no Qt 6 plugin package on Ubuntu 24.04 / Mint 22, so
#  the package carries its own: thirdparty/imageformats-src is built here and
#  installed under /usr/lib/pixee/plugins, a directory Pixee adds to Qt's
#  plugin search path itself (see Pixee.cpp).
#
#  Needs: build-essential qt6-base-dev qt6-base-dev-tools qt6-l10n-tools
#         libavif-dev libheif-dev dpkg-dev (for dpkg-shlibdeps)
# ===========================================================================

set -euo pipefail

# ---- Args -----------------------------------------------------------------
QMAKE_BIN="${PIXEE_QMAKE:-}"
JOBS="$(nproc 2>/dev/null || echo 4)"
MAINTAINER="${PIXEE_DEB_MAINTAINER:-Dynart Interactive}"
KEEP_WORK=0

for arg in "$@"; do
    case "$arg" in
        --qmake=*)      QMAKE_BIN="${arg#*=}" ;;
        --jobs=*)       JOBS="${arg#*=}" ;;
        --maintainer=*) MAINTAINER="${arg#*=}" ;;
        --keep-work)    KEEP_WORK=1 ;;
        -h|--help)      sed -n '2,39p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *)              echo "ERROR: unknown option '$arg' (try --help)" >&2; exit 1 ;;
    esac
done

die() { echo; echo "*** Build FAILED: $*" >&2; exit 1; }

# ---- Resolve paths --------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

APPVER=""
[ -r "$REPO_ROOT/VERSION.txt" ] && APPVER="$(tr -d ' \t\r\n' < "$REPO_ROOT/VERSION.txt")"
[ -n "$APPVER" ] || die "VERSION.txt is missing or empty."

PKG="pixee"
APP_ID="net.dynart.Pixee"
WORK_DIR="$REPO_ROOT/build-deb-work"
STAGE="$WORK_DIR/stage"
DIST_DIR="$REPO_ROOT/dist"

for tool in dpkg-deb dpkg-shlibdeps dpkg-architecture strip; do
    command -v "$tool" >/dev/null 2>&1 \
        || die "$tool not found. Install: sudo apt install dpkg-dev binutils"
done
ARCH="$(dpkg-architecture -qDEB_HOST_ARCH)"
DEB="$DIST_DIR/${PKG}_${APPVER}_${ARCH}.deb"

# ---- Locate a Qt 6 qmake --------------------------------------------------
if [ -z "$QMAKE_BIN" ]; then
    for c in qmake6 qmake; do
        command -v "$c" >/dev/null 2>&1 && { QMAKE_BIN="$c"; break; }
    done
fi
[ -n "$QMAKE_BIN" ] || die "no qmake found. Install qt6-base-dev or pass --qmake=PATH."
command -v "$QMAKE_BIN" >/dev/null 2>&1 || [ -x "$QMAKE_BIN" ] \
    || die "qmake not executable: $QMAKE_BIN"

QT_VERSION="$("$QMAKE_BIN" -query QT_VERSION)"
case "$QT_VERSION" in
    6.*) ;;
    *) die "$QMAKE_BIN is Qt $QT_VERSION; Pixee needs Qt 6." ;;
esac

# A Qt from the online installer (~/Qt/...) would build fine and then produce
# a package nobody can install: dpkg-shlibdeps can only turn a library into a
# dependency if a .deb owns it.
QT_LIBS="$("$QMAKE_BIN" -query QT_INSTALL_LIBS)"
dpkg -S "$QT_LIBS/libQt6Core.so.6" >/dev/null 2>&1 \
    || die "the Qt at $QT_LIBS is not from a distro package; a system-Qt .deb must be built with the distro's qmake6 (use make-portable.sh to bundle a custom Qt)."

echo
echo "=== Pixee .deb build ==="
echo "  qmake   : $QMAKE_BIN (Qt $QT_VERSION)"
echo "  Jobs    : $JOBS"
echo "  Output  : $DEB"
echo

rm -rf "$WORK_DIR"
rm -f "$DEB"
mkdir -p "$WORK_DIR" "$DIST_DIR"

# ---- [1/5] Configure ------------------------------------------------------
echo "[1/5] qmake..."
( cd "$WORK_DIR" && "$QMAKE_BIN" "$REPO_ROOT/Pixee.pro" \
    "CONFIG+=release" "CONFIG-=debug_and_release" \
    "PREFIX=/usr" >/dev/null ) || die "qmake failed"

# ---- [2/5] Build ----------------------------------------------------------
echo "[2/5] make -j$JOBS..."
( cd "$WORK_DIR" && make -j"$JOBS" >/dev/null ) || die "make failed"

# ---- [3/5] Stage ----------------------------------------------------------
echo "[3/5] make install -> staging root..."
( cd "$WORK_DIR" && make install INSTALL_ROOT="$STAGE" >/dev/null ) \
    || die "make install failed"
BIN="$STAGE/usr/bin/Pixee"
[ -x "$BIN" ] || die "staged binary missing: $BIN"
for f in "share/applications/$APP_ID.desktop" \
         "share/metainfo/$APP_ID.metainfo.xml" \
         "share/icons/hicolor/scalable/apps/$APP_ID.svg" \
         "share/pixee/themes"; do
    [ -e "$STAGE/usr/$f" ] || die "staged file missing: usr/$f"
done
strip --strip-unneeded "$BIN"

# Bundled image-format plugins (AVIF, HEIC, PSD) -- with WebP, the formats
# every release must read (see "Required image formats" in CLAUDE.md). Built with the same qmake as the
# app, into Pixee's private plugin directory rather than Qt's own.
echo "      image-format plugins..."
PLUGIN_BUILD="$WORK_DIR/imageformats"
PLUGIN_DIR="$STAGE/usr/lib/pixee/plugins/imageformats"
mkdir -p "$PLUGIN_BUILD"
( cd "$PLUGIN_BUILD" \
    && "$QMAKE_BIN" "$REPO_ROOT/thirdparty/imageformats-src/imageformats.pro" \
        "PLUGINDIR=/usr/lib/pixee/plugins" >/dev/null \
    && make -j"$JOBS" >/dev/null \
    && make install INSTALL_ROOT="$STAGE" >/dev/null ) \
    || die "image-format plugin build failed (need libavif-dev and libheif-dev)"
PLUGINS=()
for p in libqavif.so libkimg_heif.so libkimg_psd.so; do
    [ -f "$PLUGIN_DIR/$p" ] || die "staged plugin missing: $p"
    strip --strip-unneeded "$PLUGIN_DIR/$p"
    PLUGINS+=("$PLUGIN_DIR/$p")
done
for l in avif heif psd; do
    install -D -m 644 "$REPO_ROOT/thirdparty/imageformats-src/$l/LICENSE" \
        "$STAGE/usr/share/doc/$PKG/LICENSE.$l-plugin"
done
install -D -m 644 "$REPO_ROOT/thirdparty/imageformats-src/psd/LICENSE.BSD-3-Clause" \
    "$STAGE/usr/share/doc/$PKG/LICENSE.psd-plugin.BSD-3-Clause"

# Debian wants the licence at this exact path.
DOC_DIR="$STAGE/usr/share/doc/$PKG"
mkdir -p "$DOC_DIR"
{
    echo "Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/"
    echo "Upstream-Name: Pixee"
    echo "Source: https://github.com/DynartInteractive/Pixee"
    echo
    echo "Files: *"
    echo "Copyright: $(sed -n 's/^Copyright (c) //p' "$REPO_ROOT/LICENSE" | head -n1)"
    echo "License: Expat"
    # Body of the MIT text: everything after the copyright line, indented,
    # blank lines as " ." per the machine-readable copyright format.
    sed -e '1,/^Copyright (c)/d' "$REPO_ROOT/LICENSE" \
        | sed -e '/./,$!d' -e 's/^$/./' -e 's/^/ /'
} > "$DOC_DIR/copyright"

# Normalise modes: the tree is created under the builder's umask, and a 0002
# umask (the Ubuntu/Mint default) would ship group-writable system files.
find "$STAGE" -type d -exec chmod 755 {} +
find "$STAGE" -type f -exec chmod 644 {} +
chmod 755 "$BIN"

# ---- [4/5] Dependencies + control -----------------------------------------
echo "[4/5] dependencies..."
# dpkg-shlibdeps insists on a debian/control in the current directory; a
# two-line stub is enough for it to map the binary's NEEDED libraries to the
# packages (and minimum versions) that provide them.
mkdir -p "$WORK_DIR/debian"
printf 'Source: %s\n\nPackage: %s\nArchitecture: any\n' "$PKG" "$PKG" \
    > "$WORK_DIR/debian/control"
SHLIBS="$( cd "$WORK_DIR" && dpkg-shlibdeps -O "$BIN" "${PLUGINS[@]}" 2>/dev/null \
    | sed -n 's/^shlibs:Depends=//p' )"
[ -n "$SHLIBS" ] || die "dpkg-shlibdeps produced no dependencies."

# Qt loads these at runtime, so no linker dependency reveals them:
#   libqt6sql6-sqlite  the thumbnail cache; without the driver every thumbnail
#                      is regenerated on every run
#   qt6-qpa-plugins    the xcb platform plugin -- no window without it
#   qt6-image-formats-plugins  WebP (also TIFF, TGA, ICNS, MNG, WBMP)
#   libheif-plugin-libde265    the HEVC decoder libheif loads for .heic; the
#                              bundled plugin links libheif only, and without
#                              a decoder it lists HEIC and opens none
# (libavif and libheif themselves come from dpkg-shlibdeps via the plugins.)
# Recommends are installed by default but may be removed:
#   libqt6svg6                 SVG (ships the imageformats/libqsvg.so plugin)
#   qt6-wayland                native Wayland sessions
#   qt6-gtk-platformtheme      native file dialogs / fonts on GTK desktops
DEPENDS="$SHLIBS, libqt6sql6-sqlite, qt6-qpa-plugins, qt6-image-formats-plugins, libheif-plugin-libde265"
RECOMMENDS="libqt6svg6, qt6-wayland, qt6-gtk-platformtheme"

mkdir -p "$STAGE/DEBIAN"
INSTALLED_KB="$(du -sk --exclude=DEBIAN "$STAGE" | cut -f1)"
cat > "$STAGE/DEBIAN/control" <<EOF
Package: $PKG
Version: $APPVER
Architecture: $ARCH
Maintainer: $MAINTAINER
Installed-Size: $INSTALLED_KB
Depends: $DEPENDS
Recommends: $RECOMMENDS
Section: graphics
Priority: optional
Homepage: https://pixee.dynart.net
Description: Fast, minimalist image manager
 Pixee browses folders as a thumbnail grid, opens images in a built-in
 viewer, and handles the everyday file work -- copy, move, rename, delete --
 without leaving the window.
 .
 It reads and writes ordinary folders: it keeps no library and imports
 nothing. Includes rotate / flip / crop, live colour adjustment, a metadata
 panel, a histogram and batch rename.
EOF

( cd "$STAGE" && find usr -type f -print0 | LC_ALL=C sort -z \
    | xargs -0 md5sum > DEBIAN/md5sums )
chmod 644 "$STAGE/DEBIAN/control" "$STAGE/DEBIAN/md5sums"

# No maintainer scripts on purpose: the desktop database, icon cache and
# AppStream cache are refreshed by dpkg triggers that desktop-file-utils,
# hicolor-icon-theme and appstream already register for these directories.

# ---- [5/5] Package --------------------------------------------------------
echo "[5/5] dpkg-deb..."
# --root-owner-group: files are owned by root in the archive without needing
# fakeroot. xz rather than the newer zstd default so older dpkg can read it.
dpkg-deb --root-owner-group -Zxz --build "$STAGE" "$DEB" >/dev/null \
    || die "dpkg-deb failed"

[ "$KEEP_WORK" -eq 1 ] || rm -rf "$WORK_DIR"

echo
echo "=== Done ==="
echo "  Package    : $DEB ($(du -h "$DEB" | cut -f1))"
echo "  Depends    : $DEPENDS"
echo "  Recommends : $RECOMMENDS"
echo
echo "Install:   sudo apt install $DEB"
echo "Remove:    sudo apt remove $PKG"
