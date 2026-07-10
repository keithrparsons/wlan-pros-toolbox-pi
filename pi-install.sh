#!/usr/bin/env bash
# WLAN Pros Toolbox for WLAN Pi — one-line bootstrap installer.
#
# Fetches the published v0.1.0 release bundle (pi-hosting-kit + toolbox-web) and
# runs the kit's own install.sh to host the Toolbox web app on this WLAN Pi at
#     http://<pi-ip>:8080/
#
# Intended for:
#     curl -fsSL https://raw.githubusercontent.com/keithrparsons/wlan-pros-toolbox-pi/main/pi-install.sh | sudo bash
#
# This is the interim community installer. It installs the Toolbox additively
# onto a Pi you already own (stock WLAN Pi OS, verified against OS 3.4.4 on an
# R4). It serves plain HTTP with NO authentication — for your own device on your
# own LAN only. Do not expose port 8080 to the internet.
#
# It deliberately does NOT pass --image-prep to the inner installer. That flag is
# the destructive golden-image build path (strips sudo, forces key-only SSH,
# turns on TLS + auth, wipes secrets) and is never what a normal install wants.
#
# Safe to re-run: the inner install.sh is idempotent-ish.

set -euo pipefail

RELEASE_URL="https://github.com/keithrparsons/wlan-pros-toolbox-pi/releases/latest/download/wlanpros-toolbox-on-pi.zip"

log()  { printf '==> %s\n' "$*"; }
die()  { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

# 1. Require root.
if [ "$(id -u)" -ne 0 ]; then
  die "run as root: pipe to 'sudo bash', e.g.
  curl -fsSL https://raw.githubusercontent.com/keithrparsons/wlan-pros-toolbox-pi/main/pi-install.sh | sudo bash"
fi

# 2. Preflight: ensure curl and unzip exist (apt-get install if missing).
ensure_tool() {
  tool="$1"; pkg="$2"
  if command -v "$tool" >/dev/null 2>&1; then
    return 0
  fi
  log "'$tool' not found — installing package '$pkg'"
  if command -v apt-get >/dev/null 2>&1; then
    apt-get update -qq || die "apt-get update failed; install '$pkg' manually and re-run"
    DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "$pkg" \
      || die "could not install '$pkg'; install it manually and re-run"
  else
    die "'$tool' is required but missing and apt-get is unavailable; install '$pkg' manually"
  fi
  command -v "$tool" >/dev/null 2>&1 || die "'$tool' still not available after install attempt"
}
ensure_tool curl curl
ensure_tool unzip unzip

# 3/4. If we are already inside an unpacked kit, use it. Otherwise self-fetch.
SCRIPT_DIR="$(cd "$(dirname "$0")" 2>/dev/null && pwd || true)"

run_kit() {
  kit_dir="$1"          # the pi-hosting-kit directory
  web_dir="$2"          # the toolbox-web directory
  [ -f "$kit_dir/install.sh" ] || die "install.sh not found in $kit_dir"
  [ -d "$web_dir" ] || die "web build dir not found: $web_dir"
  log "running kit installer: (cd $kit_dir && ./install.sh $web_dir)"
  ( cd "$kit_dir" && bash ./install.sh "$web_dir" )
}

if [ -n "${SCRIPT_DIR:-}" ] \
   && [ -f "$SCRIPT_DIR/pi-hosting-kit/install.sh" ] \
   && [ -d "$SCRIPT_DIR/toolbox-web" ]; then
  # Primary-alt path: script is sitting inside an already-unpacked bundle.
  log "found an unpacked kit next to this script — installing from local copy"
  run_kit "$SCRIPT_DIR/pi-hosting-kit" "$SCRIPT_DIR/toolbox-web"
else
  # Primary path: self-fetch the published release into a temp dir.
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT

  log "downloading release bundle"
  log "  $RELEASE_URL"
  curl -fsSL "$RELEASE_URL" -o "$TMP_DIR/wlanpros-toolbox-on-pi.zip" \
    || die "download failed (check the Pi's internet access and that a release exists)"

  log "unpacking bundle"
  unzip -q -o "$TMP_DIR/wlanpros-toolbox-on-pi.zip" -d "$TMP_DIR" \
    || die "unzip failed — archive may be corrupt"

  # Locate the kit and web dirs (tolerate an extra top-level folder in the zip).
  KIT_DIR="$(dirname "$(find "$TMP_DIR" -type f -name install.sh -path '*pi-hosting-kit*' | head -n1)")"
  [ -n "$KIT_DIR" ] && [ -d "$KIT_DIR" ] || die "pi-hosting-kit/install.sh not found in the bundle"
  WEB_DIR="$(dirname "$KIT_DIR")/toolbox-web"
  [ -d "$WEB_DIR" ] || WEB_DIR="$(find "$TMP_DIR" -type d -name toolbox-web | head -n1)"
  [ -n "$WEB_DIR" ] && [ -d "$WEB_DIR" ] || die "toolbox-web/ not found in the bundle"

  run_kit "$KIT_DIR" "$WEB_DIR"
fi

# 5. Success — print the reachable URL.
PI_IP="$(hostname -I 2>/dev/null | awk '{print $1}')"
[ -n "${PI_IP:-}" ] || PI_IP="<pi-ip>"

echo
log "WLAN Pros Toolbox is installed."
log "Open it from another host on your LAN:"
printf '        http://%s:8080/\n' "$PI_IP"
echo
log "Health check: curl -s http://$PI_IP:8080/toolboxapi/health"
