#!/bin/bash

PASTA="Transferencias_Teste"
mkdir -p "$PASTA"

# Ficheiros normais com conteúdo (para não terem 0 bytes)
echo "Conteudo do documento PDF" > "$PASTA/enunciado_tsa.pdf"
echo "Conteudo da fatura" > "$PASTA/fatura_luz.pdf"
echo "Dados de imagem simulados" > "$PASTA/foto_ferias.jpg"
echo "Captura de ecra" > "$PASTA/print_erro.png"
echo "Dados de video" > "$PASTA/aula_gravada.mp4"
echo "#!/bin/bash" > "$PASTA/backup.sh"
echo "print('Ola mundo')" > "$PASTA/exercicio.py"
echo "Notas soltas" > "$PASTA/apontamentos.txt"

# Ficheiros duplicados (padrão de browser e cópia)
echo "Conteudo duplicado" > "$PASTA/enunciado_tsa(1).pdf"
echo "Copia de imagem" > "$PASTA/foto_ferias_copia.jpg"

# Ficheiros vazios (0 bytes) criados com touch
touch "$PASTA/download_incompleto.pdf"
touch "$PASTA/ficheiro_corrompido.mp4"

echo "Pasta '$PASTA' criada com 12 ficheiros de teste (normais, duplicados e vazios)!"
