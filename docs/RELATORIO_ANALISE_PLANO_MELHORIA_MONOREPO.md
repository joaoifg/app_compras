# Relatório de Análise e Plano de Melhoria do Monorepo

**Projeto:** EconomizaBR (app_compras)  
**Tipo:** Monorepo (Frontend Flutter + Backend FastAPI)  
**Objetivo:** Transformar o repositório em um monorepo estruturado, facilitando escalabilidade e manutenção.

---

## 1. Análise da Situação Atual

### 1.1 Estrutura do Repositório

O repositório atual opera como um **monorepo "híbrido"**, onde o projeto Flutter ocupa a raiz e o Backend reside em uma subpasta `backend`.

| Camada | Tecnologia | Localização |
|--------|------------|-------------|
| **Frontend (Mobile)** | Flutter | Raiz do repositório |
| **Backend** | FastAPI (Python) | `backend/` |

---

### 1.2 Frontend (Mobile)

| Aspecto | Detalhe |
|---------|---------|
| **Framework** | Flutter |
| **Gerenciamento de Estado** | Riverpod |
| **Arquitetura** | Clean Architecture (camadas `core`, `data`, `domain`, `presentation` bem definidas) |
| **Dependências principais** | `dio` (HTTP), `go_router` (navegação), Firebase, Hive (banco local) |

---

### 1.3 Backend

| Aspecto | Detalhe |
|---------|---------|
| **Framework** | FastAPI (Python) |
| **ORM** | SQLAlchemy com Alembic para migrações |
| **Banco de Dados** | Suporte a PostgreSQL (via `psycopg2`), SQLite em desenvolvimento |
| **Testes** | pytest presente |
| **Containerização** | Dockerfile e docker-compose presentes |

---

### 1.4 Problemas Identificados

| # | Problema | Impacto |
|---|----------|---------|
| 1 | **Poluição da raiz** | A raiz está misturada com arquivos do Flutter (`pubspec.yaml`, `android/`, `ios/`), dificultando a visualização e a gestão do backend e de scripts de infraestrutura. |
| 2 | **Falta de padronização (Python)** | Ausência de `pyproject.toml` ou configurações explícitas de linting/formatting (Ruff, Black, Isort), levando a código inconsistente no backend. |
| 3 | **Ausência de CI/CD** | Não há workflows de CI (GitHub Actions, GitLab CI) para rodar testes e linting automaticamente. |
| 4 | **Integração manual de API** | A comunicação Frontend ↔ Backend depende de definição manual de tipos no Dart, propensa a erros de sincronia com a API Python. |
| 5 | **Gerenciamento de dependências** | Não existe um sistema unificado para rodar comandos em ambos os projetos (ex.: "rodar tudo", "testar tudo"). |

---

## 2. Plano de Melhoria Arquitetural

Objetivo: **Monorepo Estruturado** — organização clara, ferramentas padronizadas e automação para melhorar a experiência de desenvolvimento (DevEx) e a qualidade do código.

---

### 2.1 Fase 1: Reestruturação de Pastas

**Objetivo:** Organizar o repositório para separar claramente as responsabilidades.

**Estrutura proposta:**

```
/
├── apps/
│   ├── mobile/         # (Antigo root Flutter)
│   └── backend/        # (Antiga pasta backend)
├── packages/           # (Futuro: código compartilhado, scripts, contratos)
├── docs/               # Documentação geral
├── docker-compose.yml  # Orquestração global (DB + Backend)
└── README.md           # Guia de setup do monorepo
```

**Benefícios:**
- Raiz limpa e previsível
- Fácil adicionar novos apps (ex.: `apps/web`) no futuro
- Espaço para `packages/` (contratos API, utilitários compartilhados)

---

### 2.2 Fase 2: Padronização do Backend

**Objetivo:** Modernizar o ambiente Python e garantir consistência de código.

| Ação | Descrição |
|------|-----------|
| Adicionar `pyproject.toml` | Configuração única para dependências, ferramentas e metadados do projeto |
| Configurar Ruff | Linter e formatter ultra-rápido (substituto de Flake8, Black, Isort) |
| Configurar Pytest | Definir opções de pytest no `pyproject.toml` (paths, markers, cobertura) |

---

### 2.3 Fase 3: Automação e Integração (DevEx)

**Objetivo:** Melhorar a experiência de desenvolvimento com comandos únicos e (opcionalmente) geração de cliente.

| Ação | Descrição |
|------|-----------|
| **Makefile ou Taskfile** | Na raiz: comandos comuns como `make run-all`, `make test-backend`, `make dev-mobile` |
| **Geração de cliente Dart (opcional)** | Cliente Dart gerado a partir do OpenAPI do FastAPI (ex.: `swagger-dart-code-generator` ou `openapi-generator`) para reduzir erros de sincronia com a API |

---

### 2.4 Fase 4: CI/CD (Integração Contínua)

**Objetivo:** Pipelines básicas para qualidade e feedback rápido.

| Pipeline | Ações |
|----------|--------|
| **Backend** | Install dependencies → Lint (Ruff) → Test (pytest) |
| **Mobile** | Flutter analyze → Flutter test |

Ferramenta sugerida: **GitHub Actions** (ou GitLab CI, conforme o repositório).

---

## 3. Tarefas Divididas

Tarefas práticas derivadas do plano, agrupadas por prioridade.

---

### Grupo 1: Organização (Prioridade Alta)

| # | Tarefa | Detalhes |
|---|--------|----------|
| 1.1 | **Mover projeto Flutter** | Criar pasta `apps/mobile` e mover todo o conteúdo da raiz (exceto `.git` e `backend`) para lá. |
| 1.2 | **Mover projeto Backend** | Mover `backend/` para `apps/backend`. |
| 1.3 | **Ajustar Docker** | Atualizar caminhos no `docker-compose.yml` e no `Dockerfile` para refletir a nova estrutura (`apps/backend`, etc.). |

**Recomendação:** Começar por este grupo para "limpar a casa" antes de melhorar o código interno.

---

### Grupo 2: Backend Quality (Prioridade Média)

| # | Tarefa | Detalhes |
|---|--------|----------|
| 2.1 | **Configurar tooling Python** | Criar `apps/backend/pyproject.toml` com configurações do Ruff e Pytest. |
| 2.2 | **Aplicar linter** | Rodar Ruff no backend e corrigir violações (fix automático quando possível). |

---

### Grupo 3: Automação (Prioridade Média)

| # | Tarefa | Detalhes |
|---|--------|----------|
| 3.1 | **Criar Make/Taskfile** | Criar um arquivo na raiz para orquestrar subida de ambiente (ex.: `dev:backend`, `dev:mobile`). |
| 3.2 | **Documentação** | Atualizar README da raiz explicando a nova estrutura e como rodar cada app. |

---

### Grupo 4: CI/CD (Prioridade Baixa / Futura)

| # | Tarefa | Detalhes |
|---|--------|----------|
| 4.1 | **Setup GitHub Actions** | Criar `.github/workflows/backend.yml` e `mobile.yml` (ou equivalente no GitLab). |

---

## 4. Próximos Passos Sugeridos

1. **Iniciar pelo Grupo 1 (Organização)** — reestruturar pastas e ajustar Docker.
2. Em seguida, **Grupo 2 (Backend Quality)** — `pyproject.toml` e Ruff.
3. Depois, **Grupo 3 (Automação)** — Makefile/Taskfile e README.
4. Por fim, **Grupo 4 (CI/CD)** — workflows de integração contínua.

---

## 5. Resumo Executivo

| Fase | Foco | Resultado esperado |
|------|------|--------------------|
| **1** | Organização | Raiz limpa, `apps/mobile` e `apps/backend` definidos |
| **2** | Backend | Código Python padronizado (Ruff, Pytest em `pyproject.toml`) |
| **3** | DevEx | Comandos únicos na raiz e documentação clara |
| **4** | CI/CD | Testes e lint automáticos em cada push/PR |

Este documento serve como referência única para a evolução do monorepo do projeto EconomizaBR (app_compras).
