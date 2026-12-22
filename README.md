# LuCI AdGuard Home untuk OpenWrt 24.10.8

Menu LuCI **Services → AdGuard Home** buatan DzaWrt, khusus OpenWrt
**24.10.8**. Feed resmi 24.10.8 menyediakan inti `adguardhome`
(0.107.57-r1) tetapi tidak menyediakan aplikasi LuCI-nya, jadi aplikasi
ini mengisi kekosongan itu. Untuk OpenWrt 25.12.6 pakai
`luci-app-adguardhome` resmi dari feed, bukan repo ini.

## Fitur

Hanya tiga hal, sesuai kebutuhan:

1. **Enable / Disable** — menyalakan dan mematikan layanan resmi
   `/etc/init.d/adguardhome`, lengkap dengan status berjalan/mati dan
   keterangan otomatis menyala saat boot atau tidak.
2. **Editor YAML** — membaca dan menulis file konfigurasi resmi
   `/etc/adguardhome.yaml`. YAML divalidasi oleh AdGuard Home sendiri
   (`--check-config`) sebelum disimpan; YAML yang rusak ditolak dan
   file lama tidak ditimpa. Sebelum menimpa, cadangan
   `/etc/adguardhome.yaml.bak.<tanggal-jam>` dibuat otomatis. Bila
   layanan sedang berjalan, layanan di-restart sesudah simpan.
3. **Update core** — memperbarui paket resmi `adguardhome` lewat
   `opkg update` lalu `opkg upgrade adguardhome`, dengan log hasil di
   halaman yang sama. Tidak ada binary yang diunduh dari sumber lain.

Plus tombol membuka Web UI AdGuard Home di port 3000. Pengaturan DNS,
blocklist, dan per perangkat tetap dilakukan di Web UI AdGuard Home,
bukan di menu ini.

## Keamanan boot

Aplikasi ini murni antarmuka: tidak ada daemon, tidak ada init script,
tidak ada trigger boot. Memasangnya tidak mengubah keadaan layanan
AdGuard Home yang sudah ada. Helper
`/usr/libexec/adguardhome-luci` hanya berjalan saat tombol di halaman
LuCI ditekan.

## Install (1 perintah)

Unggah file `luci-app-adguardhome_1.0.2-r1_all.ipk` ke `/tmp` di router
(lewat LuCI System → Software → Upload Package, atau SCP), lalu jalankan
satu perintah ini di terminal router:

```
opkg update && opkg install adguardhome /tmp/luci-app-adguardhome_1.0.2-r1_all.ipk && /etc/init.d/adguardhome stop && /etc/init.d/adguardhome disable && echo "Terpasang, posisi OFF"
```

Perintah itu sekalian mematikan inti resmi sesudah pasang, karena inti
resmi bisa aktif sendiri saat terpasang. Sesudah itu refresh LuCI dan
buka **Services → AdGuard Home**: status harus Mati, tombol Enable bisa
ditekan, Disable terkunci. Tekan Enable untuk menyalakan, lalu buka
Web UI port 3000 untuk setup awalnya (username, password, port DNS).
Tombol Enable/Disable mengikuti keadaan asli layanan resmi dan
diperbarui otomatis tiap 5 detik.

## Uninstall

```
opkg remove luci-app-adguardhome
```

Perintah itu hanya menghapus menu LuCI-nya; inti AdGuard Home dan
konfigurasinya tetap ada. Bila inti juga mau dihapus:

```
opkg remove luci-app-adguardhome adguardhome
```

## Build .ipk

Tanpa SDK, cukup:

```
sh scripts/build-ipk.sh
```

Hasilnya `luci-app-adguardhome_1.0.2-r1_all.ipk` (arsitektur `all`).
Source package gaya feed OpenWrt ada di `luci-app-adguardhome/`
(Makefile + files/), jadi bisa juga dibangun dengan SDK 24.10.8.

Build di GitHub Actions: salin `workflow-siap/build.yml` menjadi
`.github/workflows/build.yml` di repo ini, lalu jalankan workflow
"Build luci-app-adguardhome" dari tab Actions. Hasil .ipk tersedia
sebagai artifact.

## Batasan

- Hanya untuk OpenWrt 24.10.8 (format .ipk, opkg).
- Bergantung pada paket resmi `adguardhome`; versi inti mengikuti feed
  resmi 24.10.8.
- Editor YAML menampilkan seluruh file apa adanya, termasuk hash
  password AdGuard Home. Jangan membagikan tangkapan layar halaman ini.
- Workdir resmi paket 24.10.8 adalah `/var/lib/adguardhome`.

## Kredit

Dibuat oleh **DzaWrt**. Lisensi MIT, lihat file `LICENSE`.

Tiap run workflow menerbitkan Release baru bertag unik
`luci-adguardhome-24.10.8-<tanggal>-run<id>`; Release lama tetap
tersimpan di GitHub. Builder tidak pernah menghapus atau menimpa
hasil apa pun, penghapusan hanya manual oleh pemilik repo.
