#!/bin/sh
# Rakit .ipk luci-app-adguardhome. DzaWrt.
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-$ROOT/luci-app-adguardhome_1.0.2-r1_all.ipk}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/data/usr/libexec" "$WORK/data/usr/share/luci/menu.d" \
	"$WORK/data/usr/share/rpcd/acl.d" \
	"$WORK/data/www/luci-static/resources/view/adguardhome" "$WORK/control"
F="$ROOT/luci-app-adguardhome/files"
install -m 755 "$F/root/usr/libexec/adguardhome-luci" "$WORK/data/usr/libexec/"
install -m 644 "$F/root/usr/share/luci/menu.d/luci-app-adguardhome.json" "$WORK/data/usr/share/luci/menu.d/"
install -m 644 "$F/root/usr/share/rpcd/acl.d/luci-app-adguardhome.json" "$WORK/data/usr/share/rpcd/acl.d/"
install -m 644 "$F/htdocs/luci-static/resources/view/adguardhome/main.js" "$WORK/data/www/luci-static/resources/view/adguardhome/"
SIZE="$(du -sk "$WORK/data" | cut -f1)"
cat > "$WORK/control/control" <<EOF
Package: luci-app-adguardhome
Version: 1.0.2-r1
Depends: libc, luci-base, adguardhome
Section: luci
Architecture: all
Installed-Size: $SIZE
Maintainer: DzaWrt
Description: Menu LuCI Services > AdGuard Home untuk OpenWrt 24.10.8: Enable/Disable layanan resmi adguardhome, editor YAML /etc/adguardhome.yaml, dan Update core lewat opkg. Dibuat oleh DzaWrt.
EOF
printf '#!/bin/sh\nrm -f /tmp/luci-indexcache /tmp/luci-indexcache.* 2>/dev/null\nexit 0\n' > "$WORK/control/postinst"
chmod 755 "$WORK/control/postinst"
echo "2.0" > "$WORK/debian-binary"
tar -czf "$WORK/control.tar.gz" -C "$WORK/control" .
tar -czf "$WORK/data.tar.gz" -C "$WORK/data" .
tar -czf "$OUT" -C "$WORK" debian-binary control.tar.gz data.tar.gz
echo "$OUT"
