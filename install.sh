#!/bin/bash
# install.sh -- install the GNOME Mali session for GNOME Shell 50 / mutter 18.
# Compatible with GNOME 49 as well. Run with sudo.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ "$(id -u)" -eq 0 ] || { echo "ERROR: run with sudo" >&2; exit 1; }

echo "=== Installing GNOME Mali session (GNOME 50 / mutter 18 compatible) ==="

DROPIN_DIR=/usr/lib/systemd/user/gnome-session@gnome-mali.target.d
install -d "$DROPIN_DIR"
install -m 644 "$SCRIPT_DIR/systemd/session.conf" "$DROPIN_DIR/session.conf"
echo "  installed $DROPIN_DIR/session.conf"

install -m 755 "$SCRIPT_DIR/libexec/gnome-shell-session-wrapper" /usr/libexec/gnome-shell-session-wrapper
install -m 755 "$SCRIPT_DIR/libexec/gnome-mali-session" /usr/libexec/gnome-mali-session
echo "  installed /usr/libexec wrappers"

install -d /usr/share/gnome-session/sessions
install -m 644 "$SCRIPT_DIR/sessions/gnome-mali.session" /usr/share/gnome-session/sessions/gnome-mali.session
install -d /usr/share/wayland-sessions
install -m 644 "$SCRIPT_DIR/wayland-sessions/gnome-mali.desktop" /usr/share/wayland-sessions/gnome-mali.desktop
echo "  installed session + desktop"

echo ""
echo "=== Done. Select 'GNOME Mali' from the greeter. ==="
echo "Requires libhybris built with --enable-glvnd advertising EGL_KHR_platform_gbm,"
echo "plus libdrm-hybris.so, wlegl_server.so, and the drmadapter EGL platform."
