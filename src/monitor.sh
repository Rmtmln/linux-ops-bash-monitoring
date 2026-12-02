#!/usr/bin/env bash
set -u

SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(dirname "$SCRIPT_PATH")"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
LOG_DIR="$PROJECT_ROOT/logs"
mkdir -p "$LOG_DIR"

INTERVAL=1
TARGETS=("$@")

# Masuk ke layar alternatif (seperti htop) & kembalikan normal saat Ctrl+C
tput smcup
tput civis
trap 'tput cnorm; tput rmcup; printf "Monitoring dihentikan.\n"; exit 0' INT

while true; do
  TIMESTAMP="$(date '+%Y-%m-%d %H:%M:%S %Z')"
  LOG_FILE="$LOG_DIR/monitor_$(date +%F).log"

  OUTPUT=$(
    printf '%s\n' '================================================================================='
    printf '                        PROGRAM MONITORING KELOMPOK 1                            \n'
    printf '                        Waktu: %s                        \n' "$TIMESTAMP"
    printf '%s\n' '================================================================================='
    printf '                             SYSTEM MONITORING                                   \n'
    printf '%s\n' '---------------------------------------------------------------------------------'
    printf '[HOST] %s\n' "$(hostname)"
    printf '[BEBAN SISTEM]\n'
    uptime

    printf '%s\n' '---------------------------------------------------------------------------------'
    printf '[MEMORY]\n'
    free -h

    printf '%s\n' '---------------------------------------------------------------------------------'
    printf '[DISK]\n'
    df -h "$PROJECT_ROOT"

    printf '%s\n' '================================================================================='
    printf '                            NETWORK MONITORING                                   \n'
    printf '%s\n' '---------------------------------------------------------------------------------'
    printf '[PORT TCP LISTEN]\n'
    ss -lnt | head -n 10

    printf '\n[HTTP health-check (%d target)]\n' "${#TARGETS[@]}"
    if [[ ${#TARGETS[@]} -gt 0 ]]; then
      for URL in "${TARGETS[@]}"; do
        if CODE=$(curl --noproxy '*' -sS -o /dev/null -w '%{http_code}' --max-time 3 "$URL" 2>/dev/null); then
          if [[ "$CODE" == "200" ]]; then
            printf '  - %-28s -> STATUS: OK (HTTP %s)\n' "$URL" "$CODE"
          else
            printf '  - %-28s -> STATUS: WARNING (HTTP %s)\n' "$URL" "$CODE"
          fi
        else
          printf '  - %-28s -> STATUS: DOWN (tidak dapat terhubung)\n' "$URL"
        fi
      done
    else
      printf '%s\n' '  (Tidak ada target URL yang dipantau)'
    fi

    printf '%s\n' '================================================================================='
    printf '                            5 PROSES CPU TERATAS                                 \n'
    printf '%s\n' '---------------------------------------------------------------------------------'
    ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6
    printf '%s\n' '================================================================================='
  )

  printf '\033[H%s\033[J' "${OUTPUT//$'\n'/$'\033[K\n'}"
  printf '\n%s\n' "$OUTPUT" >> "$LOG_FILE"

  sleep "$INTERVAL"
done