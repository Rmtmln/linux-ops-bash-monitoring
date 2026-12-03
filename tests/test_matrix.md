# Matriks Pengujian Proyek — LinuxOps Monitor (Kelompok 1)

Dokumen ini berisi skenario pengujian fungsional (normal, gagal, pemulihan, dan *edge case*) untuk memverifikasi interaksi script dengan sistem operasi Linux serta layanan HTTP lokal.

> **Petunjuk pengisian:** Jalankan setiap skenario secara berurutan pada terminal, isi kolom/bagian **Hasil Aktual & Penjelasan** sesuai keluaran sebenarnya (jangan hanya menulis "berhasil"), lalu simpan tangkapan layar ke folder `evidence/` sesuai nama berkas yang disarankan.

---

## 1. Informasi Lingkungan Pengujian

| Aspek | Keterangan |
|---|---|
| **Tanggal & Waktu Uji** | *(Isi tanggal dan jam pelaksanaan, misal: 2026-12-03 22:15 WIB)* |
| **Sistem Operasi** | *(Contoh: Debian / Ubuntu 24.04 LTS — cek dengan `uname -sr` atau `lsb_release -a`)* |
| **Versi Bash** | *(Cek dengan `bash --version | head -n 1`)* |
| **Versi Python** | *(Cek dengan `python3 --version`)* |
| **Mode Jaringan Uji** | Lokal (`127.0.0.1:8080`, tanpa hak `sudo`/`root`) |
| **Penguji** | *(Isi nama anggota yang menjalankan pengujian)* |

---

## 2. Ringkasan Matriks Pengujian

| ID | Kategori | Kondisi / Langkah | Hasil yang Diharapkan | Hasil Aktual & Penjelasan | Bukti (`evidence/`) |
|---|---|---|---|---|---|
| **T01** | Normal | Nyalakan server lokal di `127.0.0.1:8080`, verifikasi dengan `ss -lnt` dan `curl -I`, lalu jalankan `./src/monitor.sh http://127.0.0.1:8080/` | Port `8080` berstatus `LISTEN`, `curl` mengembalikan `HTTP 200 OK`, dan `monitor.sh` menampilkan `STATUS: OK (HTTP 200)` | *(Isi hasil aktual & waktu uji)* | [`T01_server_curl.png`](../evidence/T01_server_curl.png), [`T01_monitor_ok.png`](../evidence/T01_monitor_ok.png) |
| **T02** | Normal | Biarkan `monitor.sh` berjalan minimal 12 detik (atau jalankan dua kali), lalu periksa file `logs/monitor_YYYY-MM-DD.log` | File log bertambah minimal 2 blok entri dengan *timestamp* berbeda (jeda sesuai `LOG_INTERVAL=10`) | *(Isi hasil aktual & selisih timestamp log)* | [`T02_log_append.png`](../evidence/T02_log_append.png) |
| **T03** | Gagal | Saat `monitor.sh` tetap berjalan, hentikan server HTTP di Terminal A menggunakan `Ctrl + C` | `monitor.sh` tidak crash, tetap memperbarui metrik OS, dan status berubah menjadi `STATUS: DOWN (tidak dapat terhubung)` | *(Isi hasil aktual saat server mati)* | [`T03_monitor_down.png`](../evidence/T03_monitor_down.png) |
| **T04** | Pemulihan | Nyalakan kembali server HTTP di Terminal A pada `127.0.0.1:8080` tanpa me-restart `monitor.sh` | Dalam ±2 detik (`INTERVAL=2`), status pada `monitor.sh` dan entri log berikutnya pulih kembali ke `STATUS: OK (HTTP 200)` | *(Isi hasil aktual saat pulih)* | [`T04_monitor_recovery.png`](../evidence/T04_monitor_recovery.png) |
| **T05** | *Edge Case* | Saat server aktif di `8080`, jalankan `./src/monitor.sh http://127.0.0.1:8080/halaman-tidak-ada` | Server merespons kode `404`; `monitor.sh` menampilkan `STATUS: WARNING (HTTP 404)` | *(Isi hasil aktual untuk kode non-200)* | [`T05_monitor_warning_404.png`](../evidence/T05_monitor_warning_404.png) |
| **T06** | *Edge Case* (Validasi Port) | Saat port `8080` masih dipakai server pertama, jalankan `./src/startExampleSite.sh` di terminal lain lalu pilih `127.0.0.1` dan port `8080` | Script mendeteksi port terpakai melalui `ss -lntH` dan menolak dengan pesan peringatan tanpa error Python *Address already in use* | *(Isi hasil aktual validasi port bentrok)* | [`T06_port_in_use.png`](../evidence/T06_port_in_use.png) |

---

## 3. Panduan Eksekusi & Lampiran Bukti per Skenario

### T01 — Kondisi Normal: Server Aktif, Port Listening, dan HTTP 200
**Langkah Eksekusi:**
1. **Terminal A:** Jalankan `./src/startExampleSite.sh`, tekan `Enter` untuk default IP `127.0.0.1` dan port `8080`.
2. **Terminal B:** Verifikasi socket dan respons HTTP sebelum menjalankan monitor:
   ```bash
   ss -lnt | grep ':8080'
   curl --noproxy '*' -I http://127.0.0.1:8080/
   ```
3. **Terminal B:** Jalankan monitoring:
   ```bash
   ./src/monitor.sh http://127.0.0.1:8080/
   ```
4. *(Opsional)* Buka `http://127.0.0.1:8080/` di browser untuk memastikan halaman `site/index.html` tampil.

**Hasil Aktual & Catatan:**
- *(Tuliskan status `ss`, status kode `curl`, serta metrik yang tampil di layar `monitor.sh`)*

**Screenshot Bukti:**
- Terminal A/B (`ss -lnt` & `curl -I`):
  ![T01 Server dan Curl](../evidence/T01_server_curl.png)
- Tampilan TUI `monitor.sh` (`STATUS: OK`):
  ![T01 Monitor OK](../evidence/T01_monitor_ok.png)
- Halaman Web Lokal (`site/index.html`):
  ![T01 Halaman Web](../evidence/T01_web_browser.png)

---

### T02 — Kondisi Normal: Penambahan Catatan Log Bertimestamp
**Langkah Eksekusi:**
1. Biarkan `./src/monitor.sh http://127.0.0.1:8080/` berjalan minimal 12 detik (agar melewati minimal 2 siklus `LOG_INTERVAL=10`), lalu hentikan dengan `Ctrl + C`.
2. Periksa ukuran dan isi entri terakhir pada log:
   ```bash
   ls -lh logs/
   grep '^\[' logs/monitor_$(date +%F).log | grep '||'
   tail -n 45 logs/monitor_$(date +%F).log
   ```

**Hasil Aktual & Catatan:**
- *(Catat dua timestamp yang muncul di log dan pastikan tidak ada data sensitif/pribadi yang perlu diredaksi)*

**Screenshot Bukti:**
![T02 Penambahan Log](../evidence/T02_log_append.png)

---

### T03 — Kondisi Gagal: Server HTTP Dimatikan Saat Monitoring Berjalan
**Langkah Eksekusi:**
1. Pastikan `./src/monitor.sh http://127.0.0.1:8080/` sedang aktif di **Terminal B**.
2. Pindah ke **Terminal A**, hentikan server HTTP hanya dengan menekan `Ctrl + C`.
3. Amati perubahan status di **Terminal B** setelah jeda 2 detik (`INTERVAL=2`) hingga 10 detik (`LOG_INTERVAL=10`).

**Hasil Aktual & Catatan:**
- *(Jelaskan apakah `monitor.sh` tetap hidup, status berubah menjadi `STATUS: DOWN (tidak dapat terhubung)`, dan tercatat di log)*

**Screenshot Bukti:**
![T03 Server Mati Status DOWN](../evidence/T03_monitor_down.png)

---

### T04 — Pemulihan (*Recovery*): Server Dinyalakan Kembali
**Langkah Eksekusi:**
1. Dengan `monitor.sh` masih berjalan di **Terminal B** (dalam kondisi `DOWN`), jalankan kembali `./src/startExampleSite.sh` di **Terminal A** pada `127.0.0.1:8080`.
2. Amati layar **Terminal B** dan periksa log setelah 10 detik.

**Hasil Aktual & Catatan:**
- *(Jelaskan berapa lama status kembali pulih menjadi `STATUS: OK (HTTP 200)` tanpa perlu me-restart `monitor.sh`)*

**Screenshot Bukti:**
![T04 Pemulihan Status OK](../evidence/T04_monitor_recovery.png)

---

### T05 — *Edge Case*: Respons HTTP Selain 200 (`404 Not Found`)
**Langkah Eksekusi:**
1. Pastikan server HTTP aktif di `127.0.0.1:8080` (**Terminal A**).
2. Di **Terminal B**, arahkan `monitor.sh` ke path yang tidak tersedia:
   ```bash
   ./src/monitor.sh http://127.0.0.1:8080/halaman-tidak-ada
   ```

**Hasil Aktual & Catatan:**
- *(Jelaskan mengapa status menjadi `STATUS: WARNING (HTTP 404)` dan bukan `DOWN` — karena koneksi TCP ke server berhasil, namun resource path tidak ditemukan)*

**Screenshot Bukti:**
![T05 HTTP 404 Warning](../evidence/T05_monitor_warning_404.png)

---

### T06 — *Edge Case*: Validasi Bentrok Port di `startExampleSite.sh`
**Langkah Eksekusi:**
1. Pastikan server pertama masih aktif di `127.0.0.1:8080` (**Terminal A**).
2. Di **Terminal B**, jalankan `./src/startExampleSite.sh`, masukkan `127.0.0.1` dan port `8080`.
3. Setelah ditolak, masukkan port kosong lain (misal `8081`) untuk memastikan validasi mengizinkan port yang tersedia.

**Hasil Aktual & Catatan:**
- *(Catat pesan peringatan penolakan port `8080` dan konfirmasi server berhasil berjalan di port alternatif seperti `8081`)*

**Screenshot Bukti:**
![T06 Validasi Port Terpakai](../evidence/T06_port_in_use.png)

---

## 4. Catatan Troubleshooting (Sebelum & Sesudah Perbaikan)

*(Isi bagian ini jika saat pengujian atau pengembangan ditemukan kendala teknis, misalnya `Connection refused`, `Permission denied`, atau `Address already in use`. Format mengikuti alur: Gejala → Hipotesis → Pemeriksaan → Tindakan).*

| Kasus | Gejala | Hipotesis | Perintah Periksa | Tindakan & Verifikasi |
|---|---|---|---|---|
| **TR-01** *(Contoh)* | *(Misal: `STATUS: DOWN` padahal server sudah dinyalakan)* | *(Port/IP tujuan pada argumen `monitor.sh` berbeda dengan port bind server)* | `ss -lnt` | *(Samakan IP & port argumen; uji ulang dan pastikan berubah menjadi `STATUS: OK`)* |
