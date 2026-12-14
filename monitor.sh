#!/usr/bin/env bash
set -euo pipefail

SAVE_LOG=false

show_help() {
  cat <<'EOF'
Uso: ./sysmon.sh [-l|--log] [-h|--help]

Opções:
  -l, --log     Guarda o relatório num ficheiro de log com data e hora.
  -h, --help    Mostra esta ajuda.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -l|--log)
      SAVE_LOG=true
      shift
      ;;
    -h|--help)
      show_help
      exit 0
      ;;
    *)
      echo "Opção desconhecida: $1" >&2
      show_help >&2
      exit 1
      ;;
  esac
done
get_uptime() {
  uptime -p 2>/dev/null || uptime | sed 's/.*up //' | sed 's/,.*//'
}

get_cpu_usage() {
  if [[ -r /proc/stat ]]; then
    read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
    total1=$((user + nice + system + idle + iowait + irq + softirq + steal))
    idle1=$((idle + iowait))

    sleep 0.2

    read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
    total2=$((user + nice + system + idle + iowait + irq + softirq + steal))
    idle2=$((idle + iowait))

    total_diff=$((total2 - total1))
    idle_diff=$((idle2 - idle1))

    if [[ "$total_diff" -gt 0 ]]; then
      awk -v t="$total_diff" -v i="$idle_diff" 'BEGIN { printf "%.1f%%", ((t - i) / t) * 100 }'
      return
    fi
  fi

  LC_ALL=C top -bn1 | awk -F',' '/Cpu\(s\)/ {
    for (i=1; i<=NF; i++) {
      if ($i ~ /id/) {
        gsub(/[^0-9.]/, "", $i)
        printf "%.1f%%\n", 100 - $i
        exit
      }
    }
  }'
}

get_ram_usage() {
  if command -v free >/dev/null 2>&1; then
    free -m | awk '/^Mem:/ {
      used=$3; total=$2;
      pct = (total > 0) ? (used / total) * 100 : 0;
      printf "%d MiB / %d MiB (%.1f%%)\n", used, total, pct
    }'
  else
    echo "Indisponível"
  fi
}

get_disk_usage() {
  df -h / | awk 'NR==2 { printf "Montagem %s: %s usados de %s (%s)\n", $6, $3, $2, $5 }'
}

get_local_ip() {
  local ip=""
  if command -v ip >/dev/null 2>&1; then
    ip=$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if ($i=="src") {print $(i+1); exit}}')
  fi
  if [[ -z "$ip" ]] && command -v hostname >/dev/null 2>&1; then
    ip=$(hostname -I 2>/dev/null | awk '{print $1}')
  fi
  echo "${ip:-Indisponível}"
}

get_public_ip() {
  if command -v curl >/dev/null 2>&1; then
    local pub_ip
    pub_ip=$(curl -fsS --max-time 3 https://api.ipify.org 2>/dev/null || true)
    if [[ -n "$pub_ip" ]]; then
      echo "$pub_ip"
      return
    fi
  fi
  echo "Indisponível (sem ligação ou curl)"
}
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="${SCRIPT_DIR}/logs"

timestamp="$(date '+%Y-%m-%d %H:%M:%S')"
cpu="$(get_cpu_usage)"
ram="$(get_ram_usage)"
disk="$(get_disk_usage)"
up="$(get_uptime)"
local_ip="$(get_local_ip)"
public_ip="$(get_public_ip)"

report=$(cat <<EOF
============================================================
MONITOR DE SISTEMA RÁPIDO
Data/Hora : ${timestamp}
Host      : $(hostname)
============================================================
Uptime    : ${up}
CPU       : ${cpu}
RAM       : ${ram}
Disco (/) : ${disk}
IP Local  : ${local_ip}
IP Público: ${public_ip}
============================================================
EOF
)

printf "%s\n" "$report"

if [[ "$SAVE_LOG" == true ]]; then
  mkdir -p "$LOG_DIR"
  file_stamp="$(date '+%Y-%m-%d_%H-%M-%S')"
  log_file="${LOG_DIR}/sysmon_${file_stamp}.log"
  printf "%s\n" "$report" > "$log_file"
  echo "Log guardado em: ${log_file}"
fi
