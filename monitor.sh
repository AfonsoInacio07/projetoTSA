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
