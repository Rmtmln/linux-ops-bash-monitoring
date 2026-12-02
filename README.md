# Linux System & HTTP Service Monitor (Bash)

![Platform](https://img.shields.io/badge/Platform-Linux%20(Debian%2FUbuntu)-blue)
![Shell](https://img.shields.io/badge/Shell-GNU%20Bash%204%2B-green)
![Course](https://img.shields.io/badge/Mata%20Kuliah-Sistem%20Operasi-orange)

**Proyek Akhir Mata Kuliah Sistem Operasi (Pertemuan 15) — Kelompok 1**

Program pemantauan sumber daya sistem operasi Linux dan ketersediaan layanan HTTP (*health-check*) berbasis **Bash Script**. Dirancang untuk berinteraksi langsung dengan utilitas inti sistem operasi secara *real-time* di terminal tanpa efek berkedip (*flicker-free*) serta mencatat riwayat pemantauan secara otomatis.

---

## Daftar Isi

- [Fitur Utama](#fitur-utama)
- [Instalasi](#instalasi)
- [Cara Penggunaan](#cara-penggunaan)
- [Struktur Direktori Proyek](#struktur-direktori-proyek)
- [Skenario Pengujian](#skenario-pengujian)
- [Pemecahan Masalah (Troubleshooting)](#pemecahan-masalah-troubleshooting)

---

## Fitur Utama

1. **Pemantauan Mekanisme Sistem Operasi Linux:**
   - **Identitas & Beban Sistem (`hostname`, `uptime`):** Menampilkan nama host, durasi aktif sistem (*uptime*), jumlah pengguna aktif, serta rata-rata beban CPU (*load average* 1, 5, dan 15 menit).
   - **Manajemen Memori (`free -h`):** Memantau alokasi RAM fisik dan ruang *Swap* secara terperinci.
   - **Kapasitas Penyimpanan (`df -h`):** Memeriksa sisa kapasitas penyimpanan pada partisi tempat proyek berada.
   - **Soket Jaringan Aktif (`ss -lnt`):** Mendeteksi port TCP yang sedang membuka koneksi (`LISTEN`).
   - **Manajemen Proses (`ps`):** Menampilkan 5 proses teratas berdasarkan konsumsi persentase CPU tertinggi.
2. **Multi-Target HTTP Health-Check (`curl`):**
   - Mendukung pemantauan satu atau banyak URL secara bersamaan melalui argumen CLI.
   - Mengklasifikasikan kondisi layanan menjadi `OK` (`HTTP 200`), `WARNING` (kode status HTTP selain `200`), atau `DOWN` (gagal terhubung / melewati batas waktu 3 detik).
3. **Antarmuka Terminal Bebas Kedip (*Flicker-Free*):**
   - Memanfaatkan *Alternate Screen Buffer* (`tput smcup` / `tput rmcup`) dan urutan ANSI escape (`\033[H`, `\033[K`, `\033[J`) sehingga pembaruan layar per detik berjalan mulus di tempat tanpa mengotori *scrollback* terminal.
4. **Pencatatan Log Otomatis & Portabel:**
   - Menggunakan resolusi jalur fisik (`readlink -f "${BASH_SOURCE[0]}"`), memastikan folder `logs/` selalu dibuat di akar direktori proyek (`linux-ops-bash/logs/`) dari direktori mana pun script dieksekusi.
   - Menyimpan seluruh hasil pemantauan ke file log harian (`logs/monitor_YYYY-MM-DD.log`).

---

## Instalasi

### Prasyarat Sistem
- **Sistem Operasi:** Distribusi Linux (diuji pada Debian / Ubuntu).
- **Interpreter:** GNU Bash versi `4.0` atau lebih baru.
- **Paket Utilitas:** `coreutils`, `procps`, `iproute2`, `ncurses-bin`, dan `curl`.

### Langkah-Langkah Instalasi

1. **Kloning Repositori atau Ekstrak Arsip Proyek**
   Jika menggunakan Git:
   ```bash
   git clone <url-repositori-kelompok> linux-ops-bash
   cd linux-ops-bash
   ```
   Jika menggunakan file arsip `.zip`:
   ```bash
   unzip linux-ops-bash.zip
   cd linux-ops-bash
   ```

2. **Instalasi Dependensi Paket (Debian / Ubuntu)**
   Pastikan seluruh utilitas sistem yang dibutuhkan telah terpasang:
   ```bash
   sudo apt update
   sudo apt install -y bash coreutils procps iproute2 ncurses-bin curl
   ```

3. **Konfigurasi Izin Eksekusi**
   Berikan hak akses eksekusi (`+x`) pada script utama:
   ```bash
   chmod +x src/monitor.sh
   ```

4. **(Opsional) Instalasi Global via Symlink**
   Agar script dapat dijalankan dari direktori mana saja tanpa mengetik jalur lengkap:
   ```bash
   sudo ln -sf "$(pwd)/src/monitor.sh" /usr/local/bin/linux-monitor
   ```
   *(Berkat pelacakan `readlink -f` di dalam script, file log akan tetap tersimpan rapi di folder `logs/` milik direktori proyek meskipun dipanggil lewat perintah global `linux-monitor`).*

---

## Cara Penggunaan

### 1. Monitoring Sistem Saja (Tanpa Target HTTP)
Jalankan dari direktori akar proyek:
```bash
./src/monitor.sh
```
*(Atau ketik `linux-monitor` jika Anda memasang symlink global pada langkah instalasi ke-4).*

### 2. Monitoring Sistem + Satu Target HTTP
```bash
./src/monitor.sh [http://127.0.0.1:8081](http://127.0.0.1:8081)
```

### 3. Monitoring Sistem + Multi-Target HTTP
Masukkan beberapa URL target dipisahkan dengan spasi:
```bash
./src/monitor.sh [http://127.0.0.1:8081](http://127.0.0.1:8081) [http://127.0.0.1:8082](http://127.0.0.1:8082)
```

### 4. Menghentikan Program
Tekan kombinasi tombol **`Ctrl + C`**. Program akan menangkap sinyal interupsi (`SIGINT`) melalui `trap`, mengembalikan kursor dan tampilan terminal ke kondisi semula, serta menutup sesi pemantauan dengan aman.

---

## Struktur Direktori Proyek

```text
linux-ops-bash/
├── src/
│   └── monitor.sh               # Script utama monitoring sistem & layanan HTTP
├── logs/
│   └── monitor_YYYY-MM-DD.log   # File log otomatis hasil pemantauan (dibuat saat runtime)
├── tests/
│   └── test_matrix.md           # Matriks skenario pengujian (T01–T04)
├── evidence/                    # Bukti tangkapan layar & log hasil pengujian
├── docs/
│   ├── laporan.docx             # Laporan teknis proyek akhir
│   └── presentasi.pptx          # Slide presentasi demo
├── kontribusi.md                # Catatan pembagian kerja & kontribusi anggota
└── README.md                    # Dokumentasi utama proyek
```

---

