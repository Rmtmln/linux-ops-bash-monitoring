#!/usr/bin/env bash
set -u

# --- 1. Path Proyek & Direktori Web ---
SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(dirname "$SCRIPT_PATH")"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
SITE_DIR="$PROJECT_ROOT/site"

# --- 2. Fungsi Validasi & Pengecekan Sistem ---
check_dependencies() {
  local cmd
  for cmd in python3 ss; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
      printf '[ERROR] Perintah "%s" tidak ditemukan. Pastikan sudah terpasang.\n' "$cmd" >&2
      exit 1
    fi
  done

  if [[ ! -d "$SITE_DIR" ]]; then
    printf '[ERROR] Direktori "%s" tidak ditemukan.\n' "$SITE_DIR" >&2
    exit 1
  fi

  if [[ ! -s "$SITE_DIR/index.html" ]]; then
    printf '[PERINGATAN] File "%s/index.html" belum ada atau masih kosong.\n' "$SITE_DIR"
  fi
}

is_valid_ip() {
  local ip="$1"
  local o1 o2 o3 o4

  [[ "$ip" == "localhost" ]] && return 0

  if [[ "$ip" =~ ^(0|[1-9][0-9]{0,2})\.(0|[1-9][0-9]{0,2})\.(0|[1-9][0-9]{0,2})\.(0|[1-9][0-9]{0,2})$ ]]; then
    o1="${BASH_REMATCH[1]}"
    o2="${BASH_REMATCH[2]}"
    o3="${BASH_REMATCH[3]}"
    o4="${BASH_REMATCH[4]}"
    if (( o1 <= 255 && o2 <= 255 && o3 <= 255 && o4 <= 255 )); then
      return 0
    fi
  fi

  return 1
}

is_port_in_use() {
  local ip="$1"
  local port="$2"
  local check_ip="$ip"
  local listeners

  [[ "$check_ip" == "localhost" ]] && check_ip="127.0.0.1"
  listeners="$(ss -lntH 2>/dev/null | awk '{print $4}')"

  if [[ "$check_ip" == "0.0.0.0" ]]; then
    printf '%s\n' "$listeners" | grep -Eq ":${port}$"
    return $?
  fi

  printf '%s\n' "$listeners" | grep -Eq "^(${check_ip//./\\.}|0\.0\.0\.0|\[::\]|\*):${port}$"
}

# --- 3. Fungsi Input Interaktif ---
prompt_ip() {
  local input_ip

  while true; do
    read -r -p "Masukkan IP bind [default: 127.0.0.1]: " input_ip
    [[ -z "$input_ip" ]] && input_ip="127.0.0.1"

    if ! is_valid_ip "$input_ip"; then
      printf '[!] Format IP tidak valid. Contoh: 127.0.0.1 atau localhost\n'
      continue
    fi

    if [[ "$input_ip" == "0.0.0.0" ]]; then
      printf '[INFO] 0.0.0.0 membuka akses ke jaringan luar; untuk demo modul disarankan 127.0.0.1.\n'
    fi

    BIND_IP="$input_ip"
    break
  done
}

prompt_port() {
  local input_port

  while true; do
    read -r -p "Masukkan Port [default: 8080]: " input_port
    [[ -z "$input_port" ]] && input_port="8080"

    if [[ ! "$input_port" =~ ^[1-9][0-9]*$ ]] || (( input_port < 1 || input_port > 65535 )); then
      printf '[!] Port harus berupa angka antara 1 sampai 65535.\n'
      continue
    fi

    if (( input_port < 1024 && EUID != 0 )); then
      printf '[!] Port %s butuh hak akses root (privileged port). Gunakan port >= 1024 (misal 8080).\n' "$input_port"
      continue
    fi

    if is_port_in_use "$BIND_IP" "$input_port"; then
      printf '[!] Port %s pada %s sudah dipakai proses lain. Silakan pilih port lain.\n' "$input_port" "$BIND_IP"
      continue
    fi

    PORT="$input_port"
    break
  done
}

# --- 4. Menjalankan Server ---
cleanup() {
  printf '\nServer HTTP lokal dihentikan.\n'
  exit 0
}

main() {
  check_dependencies
  prompt_ip
  prompt_port

  trap cleanup INT

  printf '\n==================================================\n'
  printf 'Menjalankan server lokal untuk: %s\n' "$SITE_DIR"
  printf 'URL aktif  : http://%s:%s/\n' "$BIND_IP" "$PORT"
  printf 'Uji monitor: ./src/monitor.sh http://%s:%s/\n' "$BIND_IP" "$PORT"
  printf 'Tekan Ctrl+C untuk menghentikan server.\n'
  printf '==================================================\n\n'

  python3 -m http.server "$PORT" --bind "$BIND_IP" --directory "$SITE_DIR"
}

main
