#!/bin/bash 

if [ $# -ne 2 ]; then
    echo "ERRO: Sintaxe incorreta."
    echo "Uso: $0 <nome_cofre> <numero_aluno>"
    echo "Exemplo: $0 MeuCofre 250001234"
    exit 1
fi

COFRE="$1"
ALUNO="$2"

REGEX_ALUNO="^2[4-5]0{3}[0-9]{4}$"
if [[ ! "$ALUNO" =~ $REGEX_ALUNO ]]; then
    echo "ERRO: Número de aluno inválido (use 24000XXXX ou 25000XXXX)."
    exit 1
fi

echo -n "Define a Master Password do cofre (mín. 8 caracteres): "
read MASTER_PASS

if [ ${#MASTER_PASS} -lt 8 ]; then
    echo "ERRO: A Master Password tem de ter pelo menos 8 caracteres."
    exit 1
fi

CONTAS="$COFRE/contas.csv"
IMPORTAR="$COFRE/chaves_importar"
CHAVES="$COFRE/chaves_guardadas"
DICIONARIO="$COFRE/palavras.txt"
RELATORIOS="$COFRE/relatorios"
LOG="$COFRE/auditoria.log"

if [ ! -d "$COFRE" ]; then
    mkdir -p "$IMPORTAR" "$CHAVES" "$RELATORIOS"
    echo "Servico;Utilizador;Password;Telemovel_Recuperacao" > "$CONTAS"
    touch "$LOG"

    echo "Tigre2026" > "$DICIONARIO"
    echo "Nebula#99" >> "$DICIONARIO"
    echo "Falcao!77" >> "$DICIONARIO"
    echo "Trovao@42" >> "$DICIONARIO"
    echo "Cipher$15" >> "$DICIONARIO"
    echo "Vortex&88" >> "$DICIONARIO"

    touch "$IMPORTAR/servidor_ssh.key"
    touch "$IMPORTAR/certificado_ssl.pem"
    touch "$IMPORTAR/codigos_2fa.txt"
    touch "$IMPORTAR/backup_github.key"

    echo "Cofre '$COFRE' inicializado com sucesso!"
else
    echo "Cofre '$COFRE' carregado com sucesso!"
fi
