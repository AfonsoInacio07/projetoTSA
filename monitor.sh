#!/bin/bash

# --- Bloco 1: Argumentos e ajuda ---
MODO_LOG="nao"

if [ "$#" -gt 1 ]; then
    echo "ERRO: Sintaxe incorreta. Uso: $0 [-l | -h]"
    exit 1
fi

if [ "$#" -eq 1 ]; then
    if [ "$1" = "-h" ]; then
        echo "Uso: $0 [-l | -h]"
        echo "  -l    Guarda o relatorio num ficheiro de log com data"
        echo "  -h    Mostra esta ajuda"
        exit 0
    elif [ "$1" = "-l" ]; then
        MODO_LOG="sim"
    else
        echo "ERRO: Opcao '$1' invalida. Use -l ou -h."
        exit 1
    fi
fi

# --- Bloco 2: Recolha de metricas ---
DATA_HOJE=$(date +%Y-%m-%d)
HORA_ATUAL=$(date +%H:%M:%S)
HOST_ATUAL=$(hostname)

UPTIME_INFO=$(uptime -p 2>/dev/null || uptime)

if [ -f /proc/stat ]; then
    CPU_IDLE=$(grep -m1 "^cpu " /proc/stat | awk '{print $5}')
    CPU_TOTAL=$(grep -m1 "^cpu " /proc/stat | awk '{sum=0; for(i=2;i<=NF;i++) sum+=$i; print sum}')
    CPU_USO=$(awk -v t="$CPU_TOTAL" -v id="$CPU_IDLE" 'BEGIN { if (t>0) printf "%.1f%%", ((t-id)/t)*100; else print "N/A" }')
else
    CPU_USO="N/A"
fi

RAM_INFO=$(free -m | grep "^Mem:" | awk '{printf "%s MB usados de %s MB", $3, $2}')
DISCO_INFO=$(df -h / | awk 'NR==2 {printf "%s usados de %s (%s)", $3, $2, $5}')

# --- Bloco 3: IP local e publico ---
REGEX_IPV4="^([0-9]{1,3}\.){3}[0-9]{1,3}$"

IP_LOCAL=$(hostname -I 2>/dev/null | awk '{print $1}')
if [ -z "$IP_LOCAL" ]; then
    IP_LOCAL="Indisponivel"
fi

IP_PUBLICO=$(curl -s --max-time 3 https://api.ipify.org 2>/dev/null)
if [[ ! "$IP_PUBLICO" =~ $REGEX_IPV4 ]]; then
    IP_PUBLICO="Indisponivel"
fi

# --- Bloco 4: Relatorio e log ---
echo "=========================================="
echo "MONITOR DE SISTEMA - $HOST_ATUAL"
echo "Data: $DATA_HOJE | Hora: $HORA_ATUAL"
echo "=========================================="
echo "Uptime : $UPTIME_INFO"
echo "CPU    : $CPU_USO"
echo "RAM    : $RAM_INFO"
echo "Disco /: $DISCO_INFO"
echo "IP Loc.: $IP_LOCAL"
echo "IP Pub.: $IP_PUBLICO"
echo "=========================================="

if [ "$MODO_LOG" = "sim" ]; then
    PASTA_LOGS="logs"
    if [ ! -d "$PASTA_LOGS" ]; then
        mkdir "$PASTA_LOGS"
    fi

    read -p "Confirma o sufixo do ficheiro de log (ex: turno1 ou enter): " SUFIXO
    if [ -z "$SUFIXO" ]; then
        FICHEIRO_LOG="$PASTA_LOGS/relatorio_${DATA_HOJE}.txt"
    else
        FICHEIRO_LOG="$PASTA_LOGS/relatorio_${DATA_HOJE}_${SUFIXO}.txt"
    fi

    echo "Relatorio de Sistema - $DATA_HOJE $HORA_ATUAL" > "$FICHEIRO_LOG"
    echo "Host: $HOST_ATUAL" >> "$FICHEIRO_LOG"
    echo "Uptime: $UPTIME_INFO" >> "$FICHEIRO_LOG"
    echo "CPU: $CPU_USO" >> "$FICHEIRO_LOG"
    echo "RAM: $RAM_INFO" >> "$FICHEIRO_LOG"
    echo "Disco /: $DISCO_INFO" >> "$FICHEIRO_LOG"
    echo "IP Local: $IP_LOCAL" >> "$FICHEIRO_LOG"
    echo "IP Publico: $IP_PUBLICO" >> "$FICHEIRO_LOG"

    echo "Log guardado em: $FICHEIRO_LOG"
fi
