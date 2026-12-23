# HashOS

**Materi lokal dan ruang belajar yang tertata dan mudah digunakan.**

HashOS adalah sistem operasi kustom berbasis **Ubuntu 24.04** dengan desktop **XFCE** dan login manager **LightDM**. Dibuat oleh **Tim Hash** sebagai proyek praktikum Sistem Operasi (TRPL), HashOS ditujukan untuk belajar pemrograman dan Linux, termasuk saat tidak ada koneksi internet.

| | |
|---|---|
| Nama / ID | HashOS / `hash-os` |
| Versi | 1.0.0 |
| Build saat ini | `hash-os-1.0.0-dev1` (channel `development`) |
| Basis | Ubuntu 24.04 (amd64) |
| Desktop | XFCE 4.18, LightDM |
| Status | Dalam pengembangan. ISO rilis (RC) belum final |

## Fitur

- **Ringan dan tertata**: XFCE dengan panel, launcher, tema, dan wallpaper HashOS sebagai default akun baru.
- **Belajar offline**: dokumentasi Python, C/C++ (cppreference), Java (OpenJDK 17), dan manual pemrograman sudah terpasang.
- **Folder `Belajar`** di home setiap pengguna baru:
  - `Panduan/index.html` : panduan langkah demi langkah memahami HashOS
  - `Linux/cheatsheet-linux.html` : cheat sheet perintah Linux
  - `Modul/BACA-DULU.txt` : petunjuk awal
  - `Pemrograman/` : contoh `halo.c`, `Halo.java`, `halo.py`, dan `cara-menjalankan.txt`
  - `Latihan/` : soal latihan
- **Alat kerja siap pakai**: `vim`, `tmux`, `htop`, `tree`, `build-essential`, `neofetch` (logo memakai `jp2a`), dan LibreOffice (Writer, Calc, Impress) berbahasa Indonesia.
- **Pusat kendali HashOS** (`team-center`), halaman sambutan, dan banner terminal.
- **Layanan monitoring** `hash-health.service`.
- **Firewall UFW**: koneksi masuk ditolak secara default, koneksi keluar diizinkan.

## Isi repository

| Folder | Fungsi |
|---|---|
| `scripts/` | Skrip otomasi: `install.sh`, `configure.sh`, dan pustaka bantu `lib/common.sh` |
| `packages/` | `custom.list`, daftar paket yang dipasang |
| `configs/` | `project.env` (identitas build), profil desktop, dan konfigurasi shell |
| `tools/team-studio/` | Generator aset (`studio.py`) dan resep penerapan (`recipe.py`) |
| `build/` | Hasil generator: `team-preview/` (aset) dan `team-overlay/` (bahan penerapan) |
| `branding/`, `assets/`, `backgrounds/` | Logo, wallpaper, dan aset visual |
| `systemd/`, `service/` | Unit dan program layanan |
| `tests/` | Pengujian |
| `docs/`, `evidence/`, `lampiran/` | Dokumentasi, bukti pengujian, dan lampiran |

## Cara menerapkan ke VM Ubuntu

Penerapan dilakukan di **VM Ubuntu 24.04 yang bersih**, bukan di komputer utama. Ambil snapshot VM terlebih dahulu.

```bash
git clone https://github.com/Ald-pe/HashOS.git ~/trpl-customos-project
cd ~/trpl-customos-project

# 1. Lihat rencana tanpa mengubah sistem
sudo bash scripts/install.sh --dry-run

# 2. Pasang paket
sudo bash scripts/install.sh --confirm-snapshot NAMA-SNAPSHOT

# 3. Bangun aset dan overlay
python3 tools/team-studio/studio.py build --root .
python3 tools/team-studio/recipe.py prepare --root .

# 4. Terapkan konfigurasi
sudo bash scripts/configure.sh --dry-run
sudo bash scripts/configure.sh --confirm-snapshot NAMA-SNAPSHOT
```

Ganti `NAMA-SNAPSHOT` dengan nama snapshot VM yang kamu buat. Opsi `--confirm-snapshot` hanya pengakuan bahwa snapshot sudah ada, skrip tidak memeriksanya. Setelah selesai, restart VM, pilih sesi **XFCE** di layar login, dan uji dengan **akun baru**, karena default desktop hanya berlaku untuk akun yang dibuat setelah penerapan.

## Membuat ISO dengan Cubic

ISO dibuat dari ISO Ubuntu Desktop 24.04 memakai [Cubic](https://github.com/PJ-Singh-001/Cubic) pada VM build terpisah. Garis besarnya:

1. Buat arsip source dari root repository, lalu salin ke terminal Cubic.
2. Pasang paket dari `packages/custom.list` di terminal Cubic (`apt-get`).
3. Jalankan `python3 tools/team-studio/recipe.py apply --root . --mode image`.
4. Salin bahan `etc/skel` (`.bashrc`, konfigurasi neofetch, folder `Belajar`) yang belum termasuk dalam manifest resep.
5. Aktifkan layanan dengan `systemctl --root=/ enable`, atur UFW dan Plymouth, lalu bangun ISO lewat halaman Generate.

Catatan teknis:

- Cubic versi 2026.09.110 berjalan di container `systemd-nspawn`, bukan chroot klasik. Pemeriksaan target pada `recipe.py` diperluas agar menerima lingkungan ini. Mode `image` tetap ditolak di luar Cubic.
- Resep saat ini hanya menerima target **Ubuntu 24.04**.
- Berkas ISO berukuran besar dan **tidak disimpan di Git**.

## Pengujian

Setelah ISO dibuat, uji di VM kosong (UEFI): live session, instalasi ke disk virtual, first boot tanpa ISO, lalu login dengan akun baru. Periksa:

```bash
echo $XDG_CURRENT_DESKTOP                 # XFCE
cat /etc/X11/default-display-manager      # /usr/sbin/lightdm
sudo ufw status verbose
systemctl status hash-health.service --no-pager
/usr/local/lib/hash-os/feature-self-test
```

Hasil setiap pengujian dicatat apa adanya (PASS, FAIL, BLOCKED, atau NOT RUN) di folder `evidence/`.

## Spesifikasi VM yang disarankan

CPU 2, RAM minimal 3800 MiB (disarankan 4 GB), disk minimal 38 GB, UEFI aktif, jaringan NAT.

## Tim

Tim Hash, Praktikum Sistem Operasi TRPL, Tahun Akademik 2026/2027.

## Lisensi dan kredit

Aset visual HashOS (logo dan wallpaper) dibuat oleh Tim Hash. Paket Ubuntu dan perangkat lunak pihak ketiga tetap mengikuti lisensi masing-masing.
Program hanya membuat berkas SVG di folder proyek dan mencetak identitas produk ke terminal. Program tidak mengubah berkas sistem atau konfigurasi shell. Jangan kumpulkan executable sementara dari `/tmp`; kumpulkan source C, konfigurasi latihan, SVG, PNG ekspor, dan bukti hasil.

Jika desktop akhir bermasalah, jangan memasang GNOME kembali atau menjalankan `apt autoremove`. Pulihkan snapshot awal bersama dosen. Berkas dalam `systemd/` hanya untuk dibaca; jangan memasang atau mengaktifkannya.
