# ✅ O Que Precisa para Funcionar Tudo

**Última atualização:** 18 de Fevereiro de 2026

Este documento lista **tudo** que você precisa fazer para o app e o backend funcionarem por completo (validação de preços, comparação de lista, supermercados próximos, etc.).

---

## 📍 Resumo Rápido

| O quê | Onde rodar | Comando |
|-------|------------|---------|
| **1. Migrations do banco** | Na pasta `backend` (Docker) | `docker-compose exec api alembic upgrade head` |
| **2. Nova migration** (store_activity + supermarkets) | Na pasta `backend` | `docker-compose exec api alembic revision --autogenerate -m "Add store activity and supermarket fields"` depois `upgrade head` |
| **3. Gerar código Flutter (Retrofit)** | **Na raiz do projeto** (`app_compras`) | `dart run build_runner build --delete-conflicting-outputs` |
| **4. Rodar backend** | Na pasta `backend` | `docker-compose up` ou `uvicorn app.main:app --reload` |
| **5. Rodar app** | Na raiz do projeto | `flutter run -d chrome` (ou outro device) |

---

## 1️⃣ Banco de Dados (Migrations)

### O que você já fez ✅

- Migration **Add price validation fields** já foi criada e aplicada:
  - Colunas em `prices`: `is_suspicious`, `needs_review`, `confirmed_count`, `rejected_count`
  - Índices correspondentes

### O que ainda falta no banco

Foram adicionados no código:

- **Tabela nova:** `store_activity`
- **Novos campos em** `supermarkets`: `place_id`, `address`, `state`, `rating`, `user_ratings_total`, `phone`, `website`, `photo_url`, `average_savings`, `total_prices_count`, `last_activity_at`, `last_google_update`, `created_at`, `updated_at`

Para o backend refletir isso no PostgreSQL, é preciso **uma nova migration**.

**Na pasta do backend** (onde está o `docker-compose.yml`):

```powershell
cd C:\Users\style\Documents\app_compras\backend
```

**Criar a migration:**

```powershell
docker-compose exec api alembic revision --autogenerate -m "Add store activity and supermarket fields"
```

**Aplicar:**

```powershell
docker-compose exec api alembic upgrade head
```

Se aparecer erro de “relation already exists” ou coluna já existe, pode ser que parte já tenha sido criada à mão; nesse caso dá para ajustar o arquivo da migration em `backend/alembic/versions/` (remover apenas o que já existe) e rodar de novo `upgrade head`.

---

## 2️⃣ Flutter: gerar código (build_runner)

O **build_runner** gera o código do **Retrofit** (API client) e deve ser executado **na raiz do projeto Flutter**, onde está o `pubspec.yaml` — **não** dentro de `backend`.

**Por que deu erro:** você rodou dentro de `backend`, onde não existe `pubspec.yaml`.

**Caminho correto:** raiz do repositório (pasta do app Flutter):

```powershell
cd C:\Users\style\Documents\app_compras
dart run build_runner build --delete-conflicting-outputs
```

Se estiver em outro diretório:

```powershell
cd C:\Users\style\Documents\app_compras
dart run build_runner build --delete-conflicting-outputs
```

Isso atualiza os arquivos gerados (ex.: `api_client.g.dart`) com os novos endpoints (ex.: `getBestMarketForList`, etc.).

---

## 3️⃣ Ordem recomendada para “funcionar tudo”

Sugestão de ordem:

1. **Backend no ar**
   - `cd backend`
   - `docker-compose up -d` (ou `docker-compose up` para ver logs)
   - Confirmar que o banco sobe e a API responde (ex.: http://localhost:8000/health)

2. **Migrations**
   - Primeira (price validation): você já aplicou ✅  
   - Segunda (store_activity + supermarkets):
     - `docker-compose exec api alembic revision --autogenerate -m "Add store activity and supermarket fields"`
     - `docker-compose exec api alembic upgrade head`

3. **Flutter**
   - Na **raiz** do projeto:  
     `dart run build_runner build --delete-conflicting-outputs`
   - Depois: `flutter pub get` (se precisar) e `flutter run -d chrome` (ou outro device)

4. **Configuração**
   - App apontando para o backend (ex.: `http://localhost:8000` ou o IP da sua máquina na rede)
   - Firebase configurado (se usar login)
   - Cidade do usuário preenchida (para comparação por cidade)

---

## 4️⃣ Checklist geral

- [ ] Backend rodando (`docker-compose up` ou uvicorn)
- [ ] Migration “Add price validation fields” aplicada ✅ (você já fez)
- [ ] Migration “Add store activity and supermarket fields” criada e aplicada
- [ ] `dart run build_runner build` executado **na raiz** do projeto (`app_compras`)
- [ ] `flutter run` na raiz do projeto
- [ ] Firebase/Google configurados (se usar)
- [ ] Pelo menos um supermercado cadastrado (com cidade)
- [ ] Usuário com cidade definida (para listas e comparação)

---

## 5️⃣ Comandos por ambiente

### PowerShell (Windows)

```powershell
# Ir para a raiz do projeto Flutter
cd C:\Users\style\Documents\app_compras

# Gerar código API (Retrofit, etc.)
dart run build_runner build --delete-conflicting-outputs

# Rodar o app
flutter run -d chrome
```

```powershell
# Backend: migrations e API
cd C:\Users\style\Documents\app_compras\backend
docker-compose up -d
docker-compose exec api alembic revision --autogenerate -m "Add store activity and supermarket fields"
docker-compose exec api alembic upgrade head
```

### Resumo do erro que você viu

- **Erro:** `no pubspec.yaml found` / `must be ran from the root directory of your package`
- **Causa:** `dart run build_runner` foi executado dentro de `backend`.
- **Solução:** rodar **na pasta onde está o `pubspec.yaml`**, ou seja, em `C:\Users\style\Documents\app_compras`.

Depois de fazer a segunda migration e o `build_runner` na raiz, o que “precisa para funcionar tudo” em termos de banco e código gerado está coberto. Se quiser, posso te passar um próximo passo tipo “testar melhor mercado” ou “testar supermercados próximos” em sequência.
