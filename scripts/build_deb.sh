#!/usr/bin/env bash
# Wraps the Rust Stagno binary (suite-rs crates/stagno) into the `stagno` .deb.
#   scripts/build_deb.sh <stagno binary> <version> <out dir>
# Same layout as the Python builds (/opt/stagno/Stagno + /usr/bin/stagno), so upgrades replace them in place and
# anything pointing at /opt/stagno/Stagno keeps working.
set -euo pipefail
bin=$1 version=$2 out=$3
here=$(cd "$(dirname "$0")/.." && pwd)
id=io.github.quezka.Stagno
arch=$(dpkg --print-architecture)
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
install -Dm755 "$bin" "$stage/opt/stagno/Stagno"
mkdir -p "$stage/usr/bin"
ln -s /opt/stagno/Stagno "$stage/usr/bin/stagno"
install -Dm644 "$here/packaging/$id.desktop" "$stage/usr/share/applications/$id.desktop"
install -Dm644 "$here/packaging/$id.metainfo.xml" "$stage/usr/share/metainfo/$id.metainfo.xml"
install -Dm644 "$here/stagno/assets/stagno.svg" "$stage/usr/share/icons/hicolor/scalable/apps/$id.svg"
"$bin" --write-icon "$stage/icon.png"
install -Dm644 "$stage/icon.png" "$stage/usr/share/icons/hicolor/256x256/apps/$id.png"
rm "$stage/icon.png"
mkdir -p "$stage/usr/share/doc/stagno"
cat > "$stage/usr/share/doc/stagno/copyright" <<COPY
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: Stagno
Source: https://github.com/Quezka/ducknet

Files: *
Copyright: $(date +%Y) Quezka <arsdom15@gmail.com>
License: GPL-3.0-or-later
 On Debian systems, the full text of the GNU General Public License version 3
 can be found in /usr/share/common-licenses/GPL-3.
COPY
size=$(du -sk "$stage/opt" "$stage/usr" | awk '{s+=$1} END {print s}')
mkdir -p "$stage/DEBIAN"
cat > "$stage/DEBIAN/control" <<CONTROL
Package: stagno
Version: $version
Architecture: $arch
Maintainer: Quezka <arsdom15@gmail.com>
Installed-Size: $size
Depends: libc6, libwebkit2gtk-4.1-0, libgtk-3-0t64 | libgtk-3-0, libglib2.0-0t64 | libglib2.0-0
Section: web
Priority: optional
Homepage: https://github.com/Quezka/ducknet
Description: Browser for DuckNet, the joke web that speaks DUCK/1
 Stagno opens duck:// pages from DuckNet servers, with tabs, history
 and bookmarks, on the system web engine.
CONTROL
mkdir -p "$out"
dpkg-deb --root-owner-group -Zxz --build "$stage" "$out/stagno_${version}_${arch}.deb"
