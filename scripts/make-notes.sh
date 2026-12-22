#!/usr/bin/env bash
# Catatan Release LuCI AdGuard Home 24.10.8.
set -euo pipefail
IPK="${1:-luci-app-adguardhome_1.0.2-r1_all.ipk}"
SHA="$(sha256sum "$IPK" | cut -d' ' -f1)"
cat <<EOF
## Download

[Download LuCI AdGuard Home 24.10.8 di Release ini](https://github.com/Wongkeren/LuCI-AdGuardHome-24/releases/tag/luci-adguardhome-24.10.8)

## Hasil build

- \`$IPK\` (dibuat oleh DzaWrt), khusus OpenWrt 24.10.8 format .ipk.
- Tiap run menerbitkan Release baru bertag unik; Release lama tetap tersimpan di GitHub; builder tidak pernah menghapus atau menimpa hasil apa pun, penghapusan hanya manual oleh pemilik repo.

## Update / isi

- Menu LuCI Services > AdGuard Home: Enable/Disable layanan resmi adguardhome, editor konfigurasi YAML /etc/adguardhome.yaml, dan Update core lewat opkg.
- OpenWrt 25 memakai LuCI AdGuard Home resmi dari feed; package ini hanya untuk 24.10.8.

## Syarat dan langkah pasang

Syarat: OpenWrt 24.10.8 persis, router terhubung internet, konfigurasi sudah dicadangkan.

1. Unggah file .ipk ke folder /tmp router (LuCI System > Software > Upload Package atau SCP).
2. Di terminal router jalankan satu perintah:

\`\`\`
opkg update && opkg install adguardhome /tmp/$IPK && /etc/init.d/adguardhome stop && /etc/init.d/adguardhome disable && echo "Terpasang, posisi OFF"
\`\`\`

3. Segarkan LuCI, buka Services > AdGuard Home, tekan Enable, lalu selesaikan setup di Web UI port 3000.

## Kelemahan / belum teruji

- Belum terbukti di hardware; uji sesudah pasang dan sesudah reboot.
- Package tidak ditandatangani feed resmi.

## SHA256

\`\`\`
$SHA  $IPK
\`\`\`
EOF
