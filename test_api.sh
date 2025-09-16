#!/bin/bash

# Script para testar todos os endpoints da API CRUD Base
# Certifique-se de que o servidor está rodando: mix phx.server

BASE_URL="http://localhost:4000"
CONTENT_TYPE="Content-Type: application/json"

echo "=== Teste Completo da API CRUD Base ==="
echo "Servidor: $BASE_URL"
echo ""

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

# Função para imprimir com cores
print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ️  $1${NC}"
}

# Verificar se o servidor está rodando
print_info "Verificando conectividade com o servidor..."
if curl -s "$BASE_URL" > /dev/null; then
    print_success "Servidor está rodando"
else
    print_error "Servidor não está respondendo em $BASE_URL"
    echo "Por favor, execute 'mix phx.server' primeiro"
    exit 1
fi

echo ""

# 1. Teste de Registro de Usuário
print_info "1. Testando registro de usuário..."
REGISTER_RESPONSE=$(curl -s -X POST "$BASE_URL/api/register" \
    -H "$CONTENT_TYPE" \
    -d '{"username": "testuser", "password": "password123"}')

if echo "$REGISTER_RESPONSE" | grep -q "User created successfully"; then
    print_success "Usuário registrado com sucesso"
    echo "Resposta: $REGISTER_RESPONSE"
else
    print_error "Falha no registro do usuário"
    echo "Resposta: $REGISTER_RESPONSE"
fi

echo ""

# 2. Teste de Login
print_info "2. Testando login..."
LOGIN_RESPONSE=$(curl -s -X POST "$BASE_URL/api/login" \
    -H "$CONTENT_TYPE" \
    -d '{"username": "testuser", "password": "password123"}')

if echo "$LOGIN_RESPONSE" | grep -q "Login successful"; then
    print_success "Login realizado com sucesso"
    
    # Extrair token JWT da resposta
    TOKEN=$(echo "$LOGIN_RESPONSE" | grep -o '"token":"[^"]*"' | cut -d'"' -f4)
    print_success "Token JWT extraído: ${TOKEN:0:50}..."
    echo "Resposta: $LOGIN_RESPONSE"
else
    print_error "Falha no login"
    echo "Resposta: $LOGIN_RESPONSE"
    exit 1
fi

echo ""

# 3. Teste de Consulta de Saldo
print_info "3. Testando consulta de saldo..."
BALANCE_RESPONSE=$(curl -s -X GET "$BASE_URL/api/balance" \
    -H "Authorization: Bearer $TOKEN")

if echo "$BALANCE_RESPONSE" | grep -q "balance"; then
    print_success "Saldo consultado com sucesso"
    echo "Resposta: $BALANCE_RESPONSE"
else
    print_error "Falha na consulta de saldo"
    echo "Resposta: $BALANCE_RESPONSE"
fi

echo ""

# 4. Teste de Venda (para adicionar saldo)
print_info "4. Testando venda (creditando saldo)..."
SELL_RESPONSE=$(curl -s -X POST "$BASE_URL/api/sell" \
    -H "$CONTENT_TYPE" \
    -H "Authorization: Bearer $TOKEN" \
    -d '{"amount": 100.0}')

if echo "$SELL_RESPONSE" | grep -q "Sale completed successfully"; then
    print_success "Venda realizada com sucesso"
    echo "Resposta: $SELL_RESPONSE"
else
    print_error "Falha na venda"
    echo "Resposta: $SELL_RESPONSE"
fi

echo ""

# 5. Teste de Compra
print_info "5. Testando compra (debitando saldo)..."
BUY_RESPONSE=$(curl -s -X POST "$BASE_URL/api/buy" \
    -H "$CONTENT_TYPE" \
    -H "Authorization: Bearer $TOKEN" \
    -d '{"amount": 50.0}')

if echo "$BUY_RESPONSE" | grep -q "Purchase completed successfully"; then
    print_success "Compra realizada com sucesso"
    echo "Resposta: $BUY_RESPONSE"
else
    print_error "Falha na compra"
    echo "Resposta: $BUY_RESPONSE"
fi

echo ""

# 6. Verificar saldo final
print_info "6. Verificando saldo final..."
FINAL_BALANCE_RESPONSE=$(curl -s -X GET "$BASE_URL/api/balance" \
    -H "Authorization: Bearer $TOKEN")

if echo "$FINAL_BALANCE_RESPONSE" | grep -q "balance"; then
    print_success "Saldo final consultado com sucesso"
    echo "Resposta: $FINAL_BALANCE_RESPONSE"
else
    print_error "Falha na consulta de saldo final"
    echo "Resposta: $FINAL_BALANCE_RESPONSE"
fi

echo ""

# 7. Teste de Erro - Compra com saldo insuficiente
print_info "7. Testando compra com saldo insuficiente (teste de erro)..."
INSUFFICIENT_BALANCE_RESPONSE=$(curl -s -X POST "$BASE_URL/api/buy" \
    -H "$CONTENT_TYPE" \
    -H "Authorization: Bearer $TOKEN" \
    -d '{"amount": 1000.0}')

if echo "$INSUFFICIENT_BALANCE_RESPONSE" | grep -q "Insufficient balance"; then
    print_success "Erro de saldo insuficiente tratado corretamente"
    echo "Resposta: $INSUFFICIENT_BALANCE_RESPONSE"
else
    print_error "Erro de saldo insuficiente não foi tratado adequadamente"
    echo "Resposta: $INSUFFICIENT_BALANCE_RESPONSE"
fi

echo ""

# 8. Teste de Erro - Login com credenciais inválidas
print_info "8. Testando login com credenciais inválidas (teste de erro)..."
INVALID_LOGIN_RESPONSE=$(curl -s -X POST "$BASE_URL/api/login" \
    -H "$CONTENT_TYPE" \
    -d '{"username": "testuser", "password": "wrongpassword"}')

if echo "$INVALID_LOGIN_RESPONSE" | grep -q "Invalid credentials"; then
    print_success "Erro de credenciais inválidas tratado corretamente"
    echo "Resposta: $INVALID_LOGIN_RESPONSE"
else
    print_error "Erro de credenciais inválidas não foi tratado adequadamente"
    echo "Resposta: $INVALID_LOGIN_RESPONSE"
fi

echo ""

# 9. Teste de Erro - Usuário já existe
print_info "9. Testando registro de usuário duplicado (teste de erro)..."
DUPLICATE_USER_RESPONSE=$(curl -s -X POST "$BASE_URL/api/register" \
    -H "$CONTENT_TYPE" \
    -d '{"username": "testuser", "password": "password123"}')

if echo "$DUPLICATE_USER_RESPONSE" | grep -q "errors"; then
    print_success "Erro de usuário duplicado tratado corretamente"
    echo "Resposta: $DUPLICATE_USER_RESPONSE"
else
    print_error "Erro de usuário duplicado não foi tratado adequadamente"
    echo "Resposta: $DUPLICATE_USER_RESPONSE"
fi

echo ""
print_success "=== Testes Concluídos ==="
echo ""
print_info "Resumo dos testes realizados:"
echo "✅ Registro de usuário"
echo "✅ Login e obtenção de token JWT"
echo "✅ Consulta de saldo"
echo "✅ Venda (crédito)"
echo "✅ Compra (débito)"
echo "✅ Validação de saldo insuficiente"
echo "✅ Validação de credenciais inválidas"
echo "✅ Validação de usuário duplicado"
echo ""
print_info "Para executar o teste de carga Gatling:"
echo "./run_gatling_test.sh"
