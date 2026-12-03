# Matriks Pengujian — LinuxOps Monitor (Kelompok 1)

- **Tanggal Uji:** *(isi tanggal & jam)*
- **Lingkungan:** *(misal: Ubuntu/Debian, Bash 5.x, `127.0.0.1:8080`)*
- **Penguji:** *(isi nama)*

## Tabel Hasil Uji

| ID | Kondisi / Langkah | Hasil Diharapkan | Hasil Aktual | Bukti |
|---|---|---|---|---|
| **T01** | Server HTTP hidup (`./src/startExampleSite.sh`), jalankan `ss -lnt`, `curl -I http://127.0.0.1:8080/`, lalu `./src/monitor.sh http://127.0.0.1:8080/` | Port `8080` `LISTEN`, `HTTP 200 OK`, tampil `STATUS: OK (HTTP 200)` | *(isi hasil aktual)* | `evidence/T01_monitor_ok.png` |
| **T02** | Biarkan `monitor.sh` berjalan >10 detik (atau jalankan 2x), cek `logs/monitor_$(date +%F).log` | File log bertambah minimal 2 entri bertimestamp | *(isi hasil aktual)* | `evidence/T02_log_append.png` |
| **T03** | Matikan server HTTP (`Ctrl + C`) saat `monitor.sh` berjalan | Tampil `STATUS: DOWN (tidak dapat terhubung)`, script tidak crash | *(isi hasil aktual)* | `evidence/T03_monitor_down.png` |
| **T04** | Nyalakan lagi server HTTP di `127.0.0.1:8080` | Status pulih kembali ke `STATUS: OK (HTTP 200)` | *(isi hasil aktual)* | `evidence/T04_monitor_recovery.png` |
| **T05** | Server hidup, uji `./src/monitor.sh http://127.0.0.1:8080/tidak-ada` | Tampil `STATUS: WARNING (HTTP 404)` | *(isi hasil aktual)* | `evidence/T05_monitor_warning_404.png` |

## Lampiran Screenshot

### T01 — Server Aktif & Status OK
![T01 Server & Curl](../evidence/T01_TestCurl.png)
![T01 ss -lnt](../evidence/T01_TestSsLNT.png)
![T01 Monitor OK](../evidence/T01_TestMonitorSh.png)

### T02 — Log Bertambah Bertimestamp
![T02 Log Append](../evidence/T02_Log_Append.png)

### T03 — Server Mati (`STATUS: DOWN`)
![T03 Monitor DOWN](../evidence/T03_MonitorDown.png)

### T04 — Server Hidup Kembali (`STATUS: OK`)
![T04 Monitor Recovery](../evidence/T04_Monitor_Recovery.png)

### T05 — Endpoint Tidak Ada (`STATUS: WARNING`)
![T05 Monitor Warning 404](../evidence/T05_warning404.png)
