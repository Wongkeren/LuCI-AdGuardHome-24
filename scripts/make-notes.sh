#!/usr/bin/env bash
# Catatan Release LuCI AdGuard Home 24.10.8.
set -euo pipefail
IPK="${1:-luci-app-adguardhome_1.0.2-r1_all.ipk}"
SHA="$(sha256sum "$IPK" | cut -d' ' -f1)"
cat <<EOF
# LuCI AdGuard Home 1.0.2-r1 for OpenWrt 24.10.8

## What's new

- LuCI Services > AdGuard Home menu for OpenWrt 24.10.8 in .ipk format.
- Enable and Disable controls for the official adguardhome service.
- YAML configuration editor for /etc/adguardhome.yaml with validation and automatic backup.
- Core update through opkg, plus a button to open the AdGuard Home Web UI on port 3000.

## Pembaruan

- Menu LuCI Services > AdGuard Home untuk OpenWrt 24.10.8 dalam format .ipk.
- Kontrol Enable dan Disable untuk layanan resmi adguardhome.
- Editor konfigurasi YAML /etc/adguardhome.yaml dengan validasi dan cadangan otomatis.
- Update core lewat opkg, plus tombol membuka Web UI AdGuard Home di port 3000.

## SHA256SUMS

    $SHA  $IPK
EOF
