#!/bin/bash

# Script para executar o teste de carga Gatling
# Requisitos: Java 8+ e Gatling instalado

GATLING_HOME=${GATLING_HOME:-"/opt/gatling"}
GATLING_CONF_DIR="$GATLING_HOME/conf"
GATLING_USER_FILES_DIR="$(pwd)/gatling"
RESULTS_DIR="$(pwd)/gatling-results"

echo "=== Teste de Carga CRUD Base API ==="
echo "Gatling Home: $GATLING_HOME"
echo "Arquivos de teste: $GATLING_USER_FILES_DIR"
echo "Diretório de resultados: $RESULTS_DIR"
echo ""

# Verifica se o Gatling está instalado
if [ ! -d "$GATLING_HOME" ]; then
    echo "❌ Gatling não encontrado em $GATLING_HOME"
    echo "Por favor, instale o Gatling ou defina a variável GATLING_HOME"
    echo ""
    echo "Instruções para instalação:"
    echo "1. Baixe o Gatling de https://gatling.io/download/"
    echo "2. Extraia para /opt/gatling ou outro diretório"
    echo "3. Exporte GATLING_HOME=/caminho/para/gatling"
    exit 1
fi

# Cria o diretório de resultados se não existir
mkdir -p "$RESULTS_DIR"

# Verifica se o servidor Phoenix está rodando
echo "🔍 Verificando se o servidor Phoenix está rodando..."
if curl -s http://localhost:4000 > /dev/null; then
    echo "✅ Servidor Phoenix está rodando na porta 4000"
else
    echo "❌ Servidor Phoenix não está rodando!"
    echo "Por favor, execute 'mix phx.server' em outra terminal primeiro."
    exit 1
fi

echo ""
echo "🚀 Iniciando teste de carga..."
echo "📊 10.000 usuários registrando simultaneamente em 30 segundos"
echo "⏱️  Aguarde aproximadamente 2-3 minutos para conclusão..."
echo ""

# Executa o teste Gatling
"$GATLING_HOME/bin/gatling.sh" \
    -sf "$GATLING_USER_FILES_DIR" \
    -rf "$RESULTS_DIR" \
    -s RegisterLoadTest

echo ""
echo "✅ Teste concluído!"
echo "📈 Relatórios disponíveis em: $RESULTS_DIR"
echo ""

# Lista os arquivos de resultado
echo "📁 Arquivos gerados:"
find "$RESULTS_DIR" -name "*.html" -exec echo "  🔗 {}" \;
