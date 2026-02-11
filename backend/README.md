# EconomizaBR Backend API

Backend FastAPI para o aplicativo EconomizaBR - Comparação colaborativa de preços de supermercado.

## Setup Inicial

### 1. Instalar Dependências

```bash
pip install -r requirements.txt
```

### 2. Configurar Variáveis de Ambiente

Copie `.env.example` para `.env` e configure:

```bash
cp .env.example .env
```

Edite `.env` com suas configurações:
- `DATABASE_URL`: URL do PostgreSQL
- `SECRET_KEY`: Chave secreta (gere com `openssl rand -hex 32`)
- `FIREBASE_CREDENTIALS_PATH`: Caminho para o arquivo JSON do Firebase Admin SDK

### 3. Iniciar PostgreSQL com Docker

```bash
docker-compose up -d postgres
```

### 4. Executar Migrações

```bash
alembic init alembic  # (já feito)
alembic revision --autogenerate -m "Initial tables"
alembic upgrade head
```

### 5. Iniciar API

```bash
# Modo desenvolvimento
uvicorn app.main:app --reload

# Ou com Docker
docker-compose up api
```

A API estará disponível em:
- **API**: http://localhost:8000
- **Docs interativa**: http://localhost:8000/docs
- **Health check**: http://localhost:8000/health

## Estrutura do Projeto

```
backend/
├── app/
│   ├── models/          # SQLAlchemy models
│   ├── schemas/         # Pydantic schemas
│   ├── api/routes/      # API endpoints
│   ├── services/        # Business logic
│   ├── utils/           # Utilities
│   ├── config.py        # Settings
│   ├── database.py      # Database setup
│   └── main.py          # FastAPI app
├── alembic/             # Database migrations
├── tests/               # Tests
├── requirements.txt     # Dependencies
├── docker-compose.yml   # Docker setup
└── Dockerfile           # Container image

```

## Próximos Passos

1. Implementar rotas da API em `app/api/routes/`
2. Adicionar Firebase Admin SDK para validação de tokens
3. Implementar endpoints completos (auth, products, prices, shopping_lists)
4. Adicionar testes unitários e de integração
5. Deploy (Railway, Render, ou AWS)

## Tecnologias

- **FastAPI**: Framework web moderno e rápido
- **SQLAlchemy**: ORM para banco de dados
- **PostgreSQL**: Banco de dados relacional
- **Alembic**: Migr ações de banco
- **Firebase Admin**: Autenticação
- **Pydantic**: Validação de dados
- **Docker**: Containerização
