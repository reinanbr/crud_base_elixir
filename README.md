# API CRUD em Elixir/Phoenix com SQLite e Teste de Carga Gatling

Este projeto implementa uma API RESTful completa para gestão de usuários e transações, desenvolvida em Elixir/Phoenix com SQLite como banco de dados, incluindo autenticação JWT e um teste de carga com Gatling.

## 📋 Características da API

### Modelos de Dados

**User (Usuário)**
- `username`: String única, identificador do usuário
- `password_hash`: Hash seguro da senha usando Bcrypt
- `balance`: Float, saldo do usuário (padrão: 0.0)

**Transaction (Transação)**
- `type`: String, tipo da transação ('buy' ou 'sell')
- `amount`: Float, valor da transação
- `user_id`: Integer, referência ao usuário
- `timestamp`: DateTime, momento da transação

### Endpoints da API

| Método | Endpoint | Descrição | Autenticação |
|--------|----------|-----------|--------------|
| POST | `/api/register` | Registra um novo usuário | ❌ |
| POST | `/api/login` | Autentica usuário e retorna JWT | ❌ |
| GET | `/api/balance` | Retorna saldo do usuário logado | ✅ |
| POST | `/api/buy` | Registra compra (debita saldo) | ✅ |
| POST | `/api/sell` | Registra venda (credita saldo) | ✅ |

## 🚀 Configuração e Execução

### Pré-requisitos

- Elixir 1.14+
- Erlang/OTP 25+
- SQLite3

### 1. Instalação das Dependências

```bash
cd crud_base_elixir
mix deps.get
```

### 2. Configuração do Banco de Dados

O projeto já está configurado para usar SQLite. Execute as migrations:

```bash
# Criar o banco de dados
mix ecto.create

# Executar migrations
mix ecto.migrate
```

### 3. Executar a Aplicação

```bash
mix phx.server
```

A API estará disponível em: `http://localhost:4000`

## 📖 Uso da API

### Registrar Usuário

```bash
curl -X POST http://localhost:4000/api/register \
  -H "Content-Type: application/json" \
  -d '{"username": "user1", "password": "password123"}'
```

**Resposta (201 Created):**
```json
{
  "message": "User created successfully",
  "user": {
    "id": 1,
    "username": "user1",
    "balance": 0.0
  }
}
```

### Fazer Login

```bash
curl -X POST http://localhost:4000/api/login \
  -H "Content-Type: application/json" \
  -d '{"username": "user1", "password": "password123"}'
```

**Resposta (200 OK):**
```json
{
  "message": "Login successful",
  "user": {
    "id": 1,
    "username": "user1",
    "balance": 0.0
  },
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

### Consultar Saldo

```bash
curl -X GET http://localhost:4000/api/balance \
  -H "Authorization: Bearer SEU_TOKEN_JWT"
```

**Resposta (200 OK):**
```json
{
  "balance": 0.0,
  "username": "user1"
}
```

### Realizar Compra

```bash
curl -X POST http://localhost:4000/api/buy \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer SEU_TOKEN_JWT" \
  -d '{"amount": 50.0}'
```

**Resposta (200 OK):**
```json
{
  "message": "Purchase completed successfully",
  "transaction": {
    "id": 1,
    "type": "buy",
    "amount": 50.0,
    "timestamp": "2025-09-16T03:58:25Z"
  },
  "new_balance": -50.0
}
```

### Realizar Venda

```bash
curl -X POST http://localhost:4000/api/sell \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer SEU_TOKEN_JWT" \
  -d '{"amount": 100.0}'
```

**Resposta (200 OK):**
```json
{
  "message": "Sale completed successfully",
  "transaction": {
    "id": 2,
    "type": "sell",
    "amount": 100.0,
    "timestamp": "2025-09-16T03:58:30Z"
  },
  "new_balance": 50.0
}
```

## 🔥 Teste de Carga com Gatling

### Pré-requisitos para Gatling

1. **Java 8+** instalado
2. **Gatling** baixado e instalado

### Instalação do Gatling

```bash
# Baixar Gatling (versão mais recente)
wget https://repo1.maven.org/maven2/io/gatling/highcharts/gatling-charts-highcharts-bundle/3.9.5/gatling-charts-highcharts-bundle-3.9.5-bundle.zip

# Extrair
unzip gatling-charts-highcharts-bundle-3.9.5-bundle.zip

# Mover para /opt (opcional)
sudo mv gatling-charts-highcharts-bundle-3.9.5 /opt/gatling

# Configurar variável de ambiente
export GATLING_HOME=/opt/gatling
```

### Executar o Teste de Carga

1. **Certifique-se de que a API está rodando:**
```bash
mix phx.server
```

2. **Execute o script de teste Gatling:**
```bash
./run_gatling_test.sh
```

### Configuração do Teste

O teste de carga está configurado para:
- **10.000 usuários** únicos registrando simultaneamente
- **Duração**: 30 segundos (aproximadamente 333 usuários/segundo)
- **Validações**: Taxa de sucesso > 85%, tempo médio < 3s

### Cenário do Teste

```scala
// Injeta 10.000 usuários ao longo de 30 segundos
rampUsers(10000) during (30 seconds)

// Validações de performance
global.responseTime.max.lt(15000)      // Tempo máximo: 15 segundos
global.responseTime.mean.lt(3000)      // Tempo médio: 3 segundos
global.successfulRequests.percent.gt(85) // Taxa de sucesso: > 85%
```

### Análise dos Resultados

Após a execução, os relatórios HTML serão gerados em `gatling-results/`. O relatório inclui:

- **Métricas de Performance**: Tempo de resposta (min, max, média, percentis)
- **Taxa de Transferência**: Requisições por segundo
- **Taxa de Erro**: Percentual de falhas
- **Gráficos**: Timeline de execução, distribuição de tempo de resposta

## 🏗️ Estrutura do Projeto

```
crud_base_elixir/
├── lib/
│   ├── crud_base/
│   │   ├── accounts/          # Contexto de usuários e transações
│   │   │   ├── user.ex        # Schema User
│   │   │   └── transaction.ex # Schema Transaction
│   │   ├── accounts.ex        # Funções de negócio
│   │   ├── guardian.ex        # Configuração JWT
│   │   └── repo.ex           # Configuração do banco
│   └── crud_base_web/
│       ├── controllers/
│       │   ├── user_controller.ex      # Endpoints da API
│       │   └── fallback_controller.ex  # Tratamento de erros
│       ├── plugs/
│       │   └── auth_plug.ex   # Middleware de autenticação
│       └── router.ex          # Definição de rotas
├── priv/
│   └── repo/
│       └── migrations/        # Migrations do banco
├── gatling/                   # Scripts de teste Gatling
│   ├── RegisterLoadTest.scala
│   └── CrudBaseLoadTest.scala
├── config/                    # Configurações do Phoenix
├── run_gatling_test.sh       # Script para executar testes
└── mix.exs                   # Dependências Elixir
```

## 🔒 Segurança

- **Senhas**: Hash seguro usando Bcrypt
- **JWT**: Autenticação stateless com tokens JWT
- **Validações**: Validação rigorosa de entrada em todos os endpoints
- **CORS**: Configurado para APIs REST

## 📊 Banco de Dados

O projeto usa SQLite com as seguintes tabelas:

**users**
```sql
CREATE TABLE users (
  id INTEGER PRIMARY KEY,
  username VARCHAR NOT NULL UNIQUE,
  password_hash VARCHAR NOT NULL,
  balance REAL DEFAULT 0.0,
  inserted_at TIMESTAMP NOT NULL,
  updated_at TIMESTAMP NOT NULL
);
```

**transactions**
```sql
CREATE TABLE transactions (
  id INTEGER PRIMARY KEY,
  type VARCHAR NOT NULL,
  amount REAL NOT NULL,
  timestamp TIMESTAMP NOT NULL,
  user_id INTEGER NOT NULL REFERENCES users(id),
  inserted_at TIMESTAMP NOT NULL,
  updated_at TIMESTAMP NOT NULL
);
```

## 🚨 Tratamento de Erros

A API trata adequadamente os seguintes cenários:
- Usuário já existe (409 Conflict)
- Credenciais inválidas (401 Unauthorized)
- Saldo insuficiente para compras (422 Unprocessable Entity)
- Token JWT inválido/expirado (401 Unauthorized)
- Dados de entrada inválidos (400 Bad Request)

## 📈 Métricas e Monitoramento

- **Phoenix LiveDashboard**: Disponível em `/dev/dashboard` (desenvolvimento)
- **Logs estruturados**: Logger nativo do Elixir
- **Telemetria**: Métricas de banco de dados e HTTP

## 🔧 Desenvolvimento

### Executar Testes

```bash
mix test
```

### Compilar

```bash
mix compile
```

### Verificar Dependências

```bash
mix deps.check
```

### Reset do Banco

```bash
mix ecto.reset
```

---

**Desenvolvido com ❤️ usando Elixir/Phoenix**
