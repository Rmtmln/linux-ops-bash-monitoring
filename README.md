# Linux System & HTTP Service Monitor (Bash)

![Platform](https://img.shields.io/badge/Platform-Linux%20(Debian%2FUbuntu)-blue)
![Shell](https://img.shields.io/badge/Shell-GNU%20Bash%204%2B-green)
![Course](https://img.shields.io/badge/Mata%20Kuliah-Sistem%20Operasi-orange)

**Proyek Akhir Mata Kuliah Sistem Operasi (Pertemuan 15) — Kelompok 1**

Program pemantauan sumber daya sistem operasi Linux dan ketersediaan layanan HTTP (*health-check*) berbasis **Bash Script**. Dirancang untuk berinteraksi langsung dengan utilitas inti sistem operasi secara *real-time* di terminal tanpa efek berkedip (*flicker-free*) serta mencatat riwayat pemantauan secara otomatis.

---

## Daftar Isi

- [Fitur Utama](#fitur-utama)
- [Diagram Arsitektur](#diagram-arsitektur)
- [Instalasi & Persiapan](#instalasi--persiapan)
- [Cara Penggunaan](#cara-penggunaan)
- [Struktur Direktori Proyek](#struktur-direktori-proyek)
- [Skenario Pengujian](#skenario-pengujian)
- [Pemecahan Masalah (Troubleshooting)](#pemecahan-masalah-troubleshooting)
- [Known Issues & Catatan Keamanan](#known-issues--catatan-keamanan)
- [Anggota Kelompok 1](#anggota-kelompok-1)

---

## Fitur Utama

1. **Pemantauan Mekanisme Sistem Operasi Linux:**
   - **Identitas & Beban Sistem (`hostname`, `uptime`):** Menampilkan nama host, durasi aktif sistem (*uptime*), jumlah pengguna aktif, serta rata-rata beban sistem (*load average* 1, 5, dan 15 menit).
   - **Manajemen Memori (`free -h`):** Memantau penggunaan RAM fisik dan ruang *Swap* secara terperinci.
   - **Kapasitas Penyimpanan (`df -h`):** Memeriksa sisa kapasitas penyimpanan pada partisi tempat proyek berada.
   - **Soket Jaringan Aktif (`ss -lnt`):** Mendeteksi port TCP yang sedang membuka koneksi (`LISTEN`).
   - **Manajemen Proses (`ps`):** Menampilkan 5 proses teratas berdasarkan konsumsi `%CPU` tertinggi.
2. **Multi-Target HTTP Health-Check (`curl`):**
   - Mendukung pemantauan nol, satu, atau banyak URL secara bersamaan melalui argumen CLI (`"$@"`).
   - Mengklasifikasikan kondisi layanan menjadi `OK` (`HTTP 200`), `WARNING` (kode status HTTP selain `200`), atau `DOWN` (gagal terhubung / melewati batas waktu 3 detik).
3. **Antarmuka Terminal Bebas Kedip (*Flicker-Free*):**
   - Memanfaatkan *Alternate Screen Buffer* (`tput smcup` / `tput rmcup`) dan urutan ANSI escape (`\033[H`, `\033[K`, `\033[J`) sehingga pembaruan layar per 2 detik berjalan mulus tanpa mengotori *scrollback* terminal.
4. **Pencatatan Log Otomatis & Portabel:**
   - Menggunakan resolusi jalur fisik (`readlink -f "${BASH_SOURCE[0]}"`), memastikan folder `logs/` selalu dibuat di akar direktori proyek (`linux-ops-bash/logs/`) dari direktori mana pun script dieksekusi.
   - Menyimpan seluruh hasil pemantauan ke file log harian (`logs/monitor_YYYY-MM-DD.log`).

---

## Diagram Arsitektur

```mermaid
flowchart LR
    User["Pengguna / Penguji"] -->|HTTP Request| Web["HTTP Server Lokal (python3 http.server / startExampleSite.sh) - 127.0.0.1:8080"]
    Web -->|Baca halaman| Site["site/index.html"]
    Monitor["src/monitor.sh"] -->|"Health-check (curl --noproxy)"| Web
    Monitor -->|"Baca metrik (hostname, uptime, free, df, ss, ps)"| OS["Kernel & Sistem Operasi Linux"]
    Monitor -->|"TUI (tput smcup/rmcup)"| Term["Layar Terminal"]
    Monitor -->|"Append snapshot (setiap 10s)"| Log["logs/monitor_YYYY-MM-DD.log"]
```

---

## Instalasi & Persiapan

### Prasyarat Sistem
- **Sistem Operasi:** Distribusi Linux (diuji pada Debian / Ubuntu).
- **Interpreter:** GNU Bash versi `4.0` atau lebih baru.
- **Paket Utilitas:** `coreutils`, `procps`, `iproute2`, `ncurses-bin`, dan `curl`.
- **Opsional (untuk layanan HTTP uji lokal):** `python3`.

### Langkah-Langkah Persiapan

1. **Kloning Repositori atau Ekstrak Arsip Proyek**
   Jika menggunakan Git:
   ```bash
   git clone https://github.com/Rmtmln/linux-ops-bash-monitoring.git linux-ops-bash
   cd linux-ops-bash
   ```
   Jika menggunakan file arsip `.zip`:
   ```bash
   unzip linux-ops-bash.zip
   cd linux-ops-bash
   ```

2. **Verifikasi Utilitas Sistem (Tanpa `sudo`)**
   Pastikan seluruh perintah sistem yang dibutuhkan sudah tersedia di perangkat:
   ```bash
   command -v bash free df ss ps curl tput python3
   ```
   *(Opsional — hanya pada perangkat pribadi jika ada paket yang belum terpasang):*
   ```bash
   sudo apt update
   sudo apt install -y bash coreutils procps iproute2 ncurses-bin curl
   ```

3. **Konfigurasi Izin Eksekusi**
   Berikan hak akses eksekusi (`+x`) pada kedua script di dalam folder `src/`:
   ```bash
   chmod +x src/monitor.sh src/startExampleSite.sh
   ```

4. **(Opsional — Khusus Perangkat Pribadi) Instalasi Global via Symlink**
   > **Catatan:** Langkah ini bersifat opsional untuk perangkat pribadi dan menggunakan `sudo`. Untuk demo utama di komputer laboratorium/VM, jalankan script langsung tanpa hak administrator.

   Agar script dapat dijalankan dari direktori mana saja pada perangkat pribadi tanpa mengetik jalur lengkap:
   ```bash
   sudo ln -sf "$(pwd)/src/monitor.sh" /usr/local/bin/linux-monitor
   ```
   *(Berkat pelacakan `readlink -f` di dalam script, file log akan tetap tersimpan rapi di folder `logs/` milik direktori proyek meskipun dipanggil lewat perintah global `linux-monitor`).*

---

## Cara Penggunaan

### 1. Menyalakan Layanan HTTP Uji Lokal (Terminal A)
Untuk skenario *health-check* mandiri, jalankan server HTTP lokal Python pada `127.0.0.1` (bukan `0.0.0.0`) yang mengarah ke direktori `site/`:

**Opsi A — Menggunakan script interaktif (Direkomendasikan):**
Script akan memeriksa dependensi (`python3`, `ss`), memvalidasi format IP bind, dan memastikan port belum dipakai proses lain sebelum menyalakan server:
```bash
./src/startExampleSite.sh
```
*(Tekan `Enter` dua kali untuk menggunakan nilai default `127.0.0.1` dan port `8080`).*

**Opsi B — Perintah manual Python:**
```bash
python3 -m http.server 8080 --bind 127.0.0.1 --directory site
```

### 2. Monitoring Sistem Saja (Tanpa Target HTTP)
Jalankan dari direktori akar proyek (Terminal B):
```bash
./src/monitor.sh
```
*(Atau ketik `linux-monitor` jika Anda memasang symlink global pada langkah persiapan ke-4).*

### 3. Monitoring Sistem + Satu Target HTTP
```bash
./src/monitor.sh http://127.0.0.1:8080
```

### 4. Monitoring Sistem + Multi-Target HTTP
Masukkan beberapa URL target dipisahkan dengan spasi:
```bash
./src/monitor.sh http://127.0.0.1:8080 http://127.0.0.1:8081
```

### 5. Memeriksa Log Hasil Pemantauan
```bash
ls -lh logs/
tail -n 45 logs/monitor_$(date +%F).log
```

### 6. Menghentikan Program & Layanan
- **Menghentikan `monitor.sh`:** Tekan **`Ctrl + C`**. Program akan menangkap sinyal interupsi (`SIGINT`) melalui `trap`, mengembalikan kursor (`tput cnorm`) dan tampilan terminal (`tput rmcup`) ke kondisi semula, lalu keluar dengan aman.
- **Menghentikan server HTTP lokal:** Tekan **`Ctrl + C`** di terminal tempat server HTTP berjalan.

### Konfigurasi
- `INTERVAL=2` di [src/monitor.sh](src/monitor.sh) mengatur jeda pembaruan layar terminal (dalam detik).
- `LOG_INTERVAL=10` di [src/monitor.sh](src/monitor.sh) mengatur jeda penulisan snapshot ke file log (dalam detik).
- `SITE_DIR="$PROJECT_ROOT/site"` di [src/startExampleSite.sh](src/startExampleSite.sh) menentukan direktori root halaman web uji lokal, dengan default bind `127.0.0.1` dan port `8080`.

---

## Struktur Direktori Proyek

```text
linux-ops-bash/
├── src/
│   ├── monitor.sh               # Script utama monitoring sistem & layanan HTTP
│   └── startExampleSite.sh      # Script interaktif untuk menjalankan server HTTP uji lokal
├── site/
│   └── index.html               # Halaman web statis lokal untuk target health-check
├── logs/
│   └── monitor_YYYY-MM-DD.log   # File log otomatis hasil pemantauan (dibuat saat runtime)
├── tests/
│   └── test_matrix.md           # Matriks skenario pengujian (T01–T05)
├── evidence/                    # Bukti tangkapan layar & log hasil pengujian (disanitasi)
├── docs/
│   ├── laporan.docx             # Laporan teknis proyek akhir
│   └── presentasi.pptx          # Slide presentasi demo
├── kontribusi.md                # Matriks peran, aktivitas/commit, dan refleksi individu
└── README.md                    # Dokumentasi utama proyek
```

---

## Skenario Pengujian

Pengujian minimum mencakup kondisi normal, gagal, pemulihan, dan *edge case* (detail bukti disiapkan pada `tests/` dan `evidence/`):

| ID  | Skenario / Kondisi | Hasil yang Diharapkan |
|-----|--------------------|-----------------------|
| T01 | Server HTTP lokal aktif (`127.0.0.1:8080`), jalankan `./src/monitor.sh http://127.0.0.1:8080` | Menampilkan `STATUS: OK (HTTP 200)` |
| T02 | Script berjalan beberapa siklus / dijalankan ulang | Catatan bertimestamp bertambah di `logs/monitor_YYYY-MM-DD.log` |
| T03 | Server HTTP dimatikan (`Ctrl + C`) saat monitoring berjalan | Menampilkan `STATUS: DOWN (tidak dapat terhubung)` dan script tetap berjalan tanpa crash |
| T04 | Server HTTP dinyalakan kembali setelah mati | Status layanan pulih kembali ke `STATUS: OK (HTTP 200)` |
| T05 | Target merespons kode HTTP selain `200` (misal endpoint tidak ditemukan `404`) | Menampilkan `STATUS: WARNING (HTTP <code>)` |

---

## Pemecahan Masalah (Troubleshooting)

| Gejala | Kemungkinan Penyebab | Langkah Diagnosis / Solusi |
|--------|----------------------|----------------------------|
| `STATUS: DOWN` padahal layanan dirasa aktif | Server belum menyala, salah port, atau salah URL target | Cek port aktif dengan `ss -lnt`, samakan IP dan port pada argumen `monitor.sh` |
| `STATUS: WARNING (HTTP 404)` | Server aktif, tetapi file/endpoint target tidak ditemukan | Pastikan direktori root server berisi `index.html` atau path URL sesuai |
| `Address already in use` saat menyalakan server uji | Port `8080` sudah dipakai proses lain | Cek dengan `ss -lnt` lalu pilih port kosong lain (misal `8081`) |
| `Permission denied` saat menjalankan `./src/monitor.sh` | File belum memiliki izin eksekusi atau berada di partisi `noexec` | Jalankan `chmod +x src/monitor.sh` atau jalankan dengan `bash src/monitor.sh` |
| Perintah `ss`, `curl`, atau `ps` tidak ditemukan | Utilitas sistem belum terpasang | Verifikasi dengan `command -v` dan pasang paket terkait atau gunakan VM/lab yang sesuai |

---

## Known Issues & Catatan Keamanan

### Keterbatasan Teknis (Known Issues)
1. **Interpretasi Metrik CPU & Beban Sistem:** Nilai `%CPU` pada keluaran `ps` merupakan statistik penggunaan proses, bukan penggunaan CPU total secara instan. Nilai *load average* dari `uptime` juga merupakan ringkasan beban/antrean sistem, bukan persentase CPU.
2. **Ketergantungan Ukuran Terminal:** Antarmuka TUI (`tput smcup`) mengasumsikan lebar terminal standar (`>= 80` kolom); pada jendela terminal yang terlalu sempit, teks pembatas dapat terlipat (*line wrapping*).
3. **Server HTTP Bersifat Lokal:** `python3 -m http.server` berjalan *single-process* untuk keperluan pembelajaran dan pengujian lokal, bukan untuk layanan produksi.
4. **Validasi Dependensi & Rotasi Log di `monitor.sh`:** `src/monitor.sh` belum memeriksa ketersediaan utilitas (`tput`, `curl`, `ss`, `free`, `df`, `ps`) sebelum memasuki mode *alternate screen*, serta belum memiliki mekanisme rotasi/penghapusan file log lama secara otomatis.

### Pertimbangan Keamanan
1. **Pembatasan Bind Address (`127.0.0.1`):** Layanan HTTP uji selalu diarahkan ke `127.0.0.1` (antarmuka *loopback*) agar hanya dapat diakses dari host yang sama dan tidak memperluas permukaan serangan ke jaringan luar.
2. **Prinsip *Least Privilege* (Tanpa `root`/`sudo`):** Seluruh alur utama monitoring dan pengujian server (port `>= 1024`) dijalankan sebagai pengguna biasa tanpa hak administrator.
3. **Sanitasi Bukti & Log:** File log di `logs/` maupun tangkapan layar di `evidence/` wajib disanitasi dari nama pengguna sensitif, kredensial, token, atau informasi servis pribadi sebelum dibagikan atau dikumpulkan.

### Rekomendasi Perbaikan
1. Menambahkan fungsi pengecekan dependensi (`command -v`) di awal `src/monitor.sh` serta memperluas `trap cleanup INT TERM` agar sinyal `SIGTERM` juga mengembalikan kursor dan layar terminal dengan bersih.
2. Menambahkan ambang batas peringatan (*threshold alerting*) otomatis saat penggunaan memori atau kapasitas disk melewati batas kritis (misal disk `> 90%`).
3. Untuk kebutuhan deployment nyata, mengganti `python3 -m http.server` dengan *web server* produksi (seperti Nginx) yang dikelola oleh *service manager* (`systemd`) serta menerapkan logging terpusat.

---

## Anggota Kelompok 1

Detail peran, aktivitas, dan refleksi individu dicatat pada [kontribusi.md](kontribusi.md).

| No | Nama | NIM | Peran Utama |
|----|------|-----|-------------|
| 1  | *(Isi nama anggota 1)* | *(NIM)* | *(Peran)* |
| 2  | *(Isi nama anggota 2)* | *(NIM)* | *(Peran)* |
| 3  | *(Isi nama anggota 3)* | *(NIM)* | *(Peran)* |

