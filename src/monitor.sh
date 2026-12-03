#!/usr/bin/env bash
set -u

# --- 1. Konfigurasi & Path Proyek ---
SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(dirname "$SCRIPT_PATH")"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
LOG_DIR="$PROJECT_ROOT/logs"
mkdir -p "$LOG_DIR"

INTERVAL=2
LOG_INTERVAL=10
TARGETS=("$@")

DIV_EQ='================================================================================='
DIV_DASH='---------------------------------------------------------------------------------'

# --- 2. Fungsi Utilitas & Cleanup ---
cleanup() {
  tput cnorm
  tput rmcup
  printf 'Monitoring dihentikan.\n'
  exit 0
}

# --- 3. Fungsi Pengumpul Data OS & Jaringan ---
check_http_targets() {
  local url code

  if [[ ${#TARGETS[@]} -eq 0 ]]; then
    printf '%s\n' '  (Tidak ada target URL yang dipantau)'
    return
  fi

  for url in "${TARGETS[@]}"; do
    if code=$(curl --noproxy '*' -sS -o /dev/null -w '%{http_code}' --max-time 3 "$url" 2>/dev/null); then
      if [[ "$code" == "200" ]]; then
        printf '  - %-28s -> STATUS: OK (HTTP %s)\n' "$url" "$code"
      else
        printf '  - %-28s -> STATUS: WARNING (HTTP %s)\n' "$url" "$code"
      fi
    else
      printf '  - %-28s -> STATUS: DOWN (tidak dapat terhubung)\n' "$url"
    fi
  done
}

collect_metrics() {
  HOST_NAME="$(hostname)"
  UPTIME_OUT="$(uptime)"
  UPTIME_OUT="${UPTIME_OUT# }"
  MEM_OUT="$(free -h)"
  DISK_OUT="$(df -h "$PROJECT_ROOT")"
  PORT_OUT="$(ss -lnt | head -n 10)"
  HTTP_OUT="$(check_http_targets)"
  PROC_OUT="$(ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6)"
}

# --- 4. Fungsi Format Tampilan & Log ---
format_screen() {
  local timestamp="$1"
  printf '%s\n' "$DIV_EQ"
  printf '                        PROGRAM MONITORING KELOMPOK 1                            \n'
  printf '                        Waktu: %s                        \n' "$timestamp"
  printf '%s\n' "$DIV_EQ"
  printf '                             SYSTEM MONITORING                                   \n'
  printf '%s\n' "$DIV_DASH"
  printf '[HOST] %s\n' "$HOST_NAME"
  printf '[BEBAN SISTEM]\n'
  printf '%s\n' "$UPTIME_OUT"

  printf '%s\n' "$DIV_DASH"
  printf '[MEMORY]\n'
  printf '%s\n' "$MEM_OUT"

  printf '%s\n' "$DIV_DASH"
  printf '[DISK]\n'
  printf '%s\n' "$DISK_OUT"

  printf '%s\n' "$DIV_EQ"
  printf '                            NETWORK MONITORING                                   \n'
  printf '%s\n' "$DIV_DASH"
  printf '[PORT TCP LISTEN]\n'
  printf '%s\n' "$PORT_OUT"

  printf '\n[HTTP health-check (%d target)]\n' "${#TARGETS[@]}"
  printf '%s\n' "$HTTP_OUT"

  printf '%s\n' "$DIV_EQ"
  printf '                            5 PROSES CPU TERATAS                                 \n'
  printf '%s\n' "$DIV_DASH"
  printf '%s\n' "$PROC_OUT"
  printf '%s\n' "$DIV_EQ"
}

format_log() {
  local log_time="$1"
  local log_date="$2"
  printf '[%s||%s||%s]\n\n' "$log_time" "$log_date" "$HOST_NAME"
  printf '[UPTIME] {%s}\n\n' "$UPTIME_OUT"
  printf '[MEMORY]\n%s\n\n' "$MEM_OUT"
  printf '[DISK]\n%s\n\n' "$DISK_OUT"
  printf '[PORT_TCP_LISTEN]\n%s\n\n' "$PORT_OUT"
  printf '[HTTPcheck(%d target)]\n%s\n\n' "${#TARGETS[@]}" "$HTTP_OUT"
  printf '[5ProcessTeratas]\n%s\n' "$PROC_OUT"
}

render_screen() {
  local output="$1"
  printf '\033[H%s\033[J' "${output//$'\n'/$'\033[K\n'}"
}

write_log() {
  local log_entry="$1"
  local log_file="$2"
  printf '\n%s\n' "$log_entry" >> "$log_file"
}

# --- 5. Loop Utama ---
main() {
  local tick=0
  local log_every=$(( LOG_INTERVAL / INTERVAL ))
  (( log_every < 1 )) && log_every=1

  tput smcup
  tput civis
  trap cleanup INT

  while true; do
    local timestamp log_time log_date log_file screen_output log_output
    timestamp="$(date '+%Y-%m-%d %H:%M:%S %Z')"
    log_time="$(date '+%H:%M:%S')"
    log_date="$(date +%F)"
    log_file="$LOG_DIR/monitor_${log_date}.log"

    collect_metrics
    screen_output="$(format_screen "$timestamp")"
    render_screen "$screen_output"

    if (( tick % log_every == 0 )); then
      log_output="$(format_log "$log_time" "$log_date")"
      write_log "$log_output" "$log_file"
    fi

    tick=$(( tick + 1 ))
    sleep "$INTERVAL"
  done
}

main
