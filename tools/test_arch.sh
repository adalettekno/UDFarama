#!/usr/bin/env bash
# Run as root inside an expendable Arch Linux container, from the repo root.
set -euo pipefail
pacman -Syu --noconfirm --needed base-devel python python-gobject gtk4 libadwaita sqlite xz hicolor-icon-theme xorg-server-xvfb xorg-xauth dbus ttf-dejavu desktop-file-utils
useradd -m builder
python tools/build_arch.py --prepare-only
build_dir="$PWD/dist/arch"
output_owner="$(stat -c '%u:%g' dist)"
trap 'chown -R "$output_owner" "$build_dir"' EXIT
chown -R builder:builder "$build_dir"
runuser -u builder -- env PKGEXT=.pkg.tar.zst bash -c 'cd dist/arch && makepkg --cleanbuild --force --noconfirm'
packages=(dist/arch/udfarama-*.pkg.tar.zst)
test "${#packages[@]}" -eq 1
pacman -U --noconfirm "${packages[0]}"
pacman -Qkk udfarama
udfarama --version
desktop-file-validate /usr/share/applications/com.adalettekno.UDFarama.desktop
test -s /usr/share/icons/hicolor/512x512/apps/com.adalettekno.UDFarama.png
test -s /usr/share/metainfo/com.adalettekno.UDFarama.metainfo.xml
test -s /usr/share/licenses/udfarama/LICENSE
# Smoke the installed sources, with no checkout on sys.path.
cd /tmp
runuser -u builder -- dbus-run-session -- xvfb-run -a python -I - <<'PY'
import sys
sys.path.insert(0, '/usr/lib/udfarama/src')
from gi.repository import GLib
from udfarama.app import UDFaramaApp
app = UDFaramaApp()
observed = []
def inspect():
    observed.append(bool(app.props.active_window))
    app.quit()
    return GLib.SOURCE_REMOVE
GLib.timeout_add(1000, inspect)
assert app.run([]) == 0
assert observed == [True]
PY
# Package removal must leave personal indexes alone.
install -d -o builder -g builder /home/builder/.local/share/com.adalettekno.UDFarama/indexes
printf 'preserve\n' > /home/builder/.local/share/com.adalettekno.UDFarama/indexes/removal-test
pacman -R --noconfirm udfarama
test ! -e /usr/bin/udfarama
test -f /home/builder/.local/share/com.adalettekno.UDFarama/indexes/removal-test
