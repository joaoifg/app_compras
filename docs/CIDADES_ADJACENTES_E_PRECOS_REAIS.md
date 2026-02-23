# Cidades Adjacentes + Infraestrutura de Preços Reais

Data: 2026-02-21

---

## Problema Resolvido

1. **Busca por cidade era restritiva**: Quem mora em Cidade Ocidental não via mercados de Valparaíso ou Luziânia, que ficam a 10 min. Agora a busca expande automaticamente para cidades vizinhas da mesma região metropolitana.

2. **Preços sem rastreio de fonte**: Não havia como diferenciar se um preço veio de digitação manual, nota fiscal ou OCR. Agora cada preço tem `source`, `confidence_score` e `source_ref`, preparando o sistema para fontes reais (NFC-e, Instagram, etc.).

---

## O que foi implementado

### Parte 1: Cidades Adjacentes

#### Mapeamento estático de vizinhança

Arquivo: `backend/app/constants/adjacent_cities.py`

Dict `ADJACENT_CITIES` cobrindo 10+ regiões metropolitanas:

| Região | Cidades mapeadas |
|--------|-----------------|
| Entorno de Brasília/DF | Brasília, Cidade Ocidental, Valparaíso, Novo Gama, Luziânia, Águas Lindas, Planaltina, Formosa, Santo Antônio do Descoberto |
| Grande São Paulo | São Paulo, Guarulhos, Osasco, SBC, Santo André, Diadema, Mauá, Carapicuíba, Barueri, Taboão, Cotia, Itaquaquecetuba, Mogi, Suzano, Embu, São Caetano |
| Grande Rio | Rio de Janeiro, Niterói, São Gonçalo, Duque de Caxias, Nova Iguaçu, São João de Meriti, Belford Roxo |
| Grande BH | Belo Horizonte, Contagem, Betim, Ribeirão das Neves, Santa Luzia, Ibirité, Sabará |
| Grande Curitiba | Curitiba, São José dos Pinhais, Colombo, Araucária, Pinhais, Campo Largo |
| Grande Goiânia | Goiânia, Aparecida de Goiânia, Trindade, Senador Canedo, Goianira |
| Grande Porto Alegre | Porto Alegre, Canoas, Gravataí, Viamão, Novo Hamburgo, São Leopoldo, Cachoeirinha, Alvorada |
| Grande Recife | Recife, Olinda, Jaboatão dos Guararapes, Paulista, Camaragibe |
| Grande Salvador | Salvador, Lauro de Freitas, Camaçari, Simões Filho |
| Baixada Santista | Santos, São Vicente, Guarujá, Praia Grande, Cubatão |
| Grande Campinas | Campinas, Hortolândia, Sumaré, Indaiatuba, Valinhos, Paulínia |

Helper `get_cities_with_adjacent(city)` retorna `[cidade] + adjacentes`. Cidade sem mapeamento retorna só ela mesma (sem quebrar nada).

#### Endpoints afetados

| Endpoint | Mudança |
|----------|---------|
| `GET /supermarkets?city=X` | Retorna mercados da cidade + adjacentes |
| `GET /supermarkets/for-me` | Sem GPS: expande busca por cidade para incluir adjacentes |
| `GET /supermarkets/{id}/promotions` | Média de preço da cidade calculada incluindo adjacentes |
| `GET /prices/product/{id}/history` | Histórico inclui preços de mercados em cidades adjacentes |
| `GET /prices/product/{id}/compare` | Comparação inclui mercados de cidades adjacentes |
| `GET /prices/product/{id}/lowest` | Menor preço buscado em toda a região metropolitana |

**Comportamento**: A busca com GPS (raio) continua funcionando igual — filtra por distância. A expansão por adjacentes só se aplica quando o filtro é por nome de cidade.

---

### Parte 2: Infraestrutura de Preços Reais

#### Novos campos na tabela `prices`

| Campo | Tipo | Default | Descrição |
|-------|------|---------|-----------|
| `source` | VARCHAR | `'manual'` | Origem do preço: `manual`, `nfc_e`, `ocr`, `instagram`, `api` |
| `confidence_score` | INTEGER | `50` | Confiança de 0 a 100 |
| `source_ref` | VARCHAR | `NULL` | Referência (URL da nota, URL do post, etc.) |

#### Confidence score automático por fonte

| Fonte | Score |
|-------|-------|
| `manual` | 50 |
| `nfc_e` | 100 |
| `ocr` | 80 |
| `api` | 70 |
| `instagram` | 60 |

#### Validação anti-sabotagem atualizada

- Preços com `source='nfc_e'` **nunca** são marcados como suspeitos (nota fiscal é confiável)
- Demais fontes continuam com a validação de ±30% / 2 desvios padrão

#### Migration Alembic

Arquivo: `backend/alembic/versions/b2c3d4e5f6a7_add_price_source_fields.py`

- Revises: `a1b2c3d4e5f6`
- Adiciona 3 colunas com `server_default` para não quebrar dados existentes
- Preços existentes recebem `source='manual'` e `confidence_score=50`

```bash
alembic upgrade head
```

---

### Parte 3: Flutter (Frontend)

#### Entidade Price atualizada

`lib/domain/entities/price.dart` — novos campos:
- `source` (String, default `'manual'`)
- `confidenceScore` (int, default `50`)
- `sourceRef` (String?, nullable)

#### Model Price atualizado

`lib/data/models/price_model.dart` — JSON mapping:
- `source` ↔ `source`
- `confidence_score` ↔ `confidenceScore`
- `source_ref` ↔ `sourceRef`

Código gerado pelo `build_runner` (freezed + json_serializable) atualizado.

---

## Arquivos criados/modificados

| Arquivo | Ação |
|---------|------|
| `backend/app/constants/__init__.py` | Criado |
| `backend/app/constants/adjacent_cities.py` | Criado |
| `backend/app/models/price.py` | Modificado — 3 campos novos |
| `backend/app/schemas/price.py` | Modificado — enum PriceSource, SOURCE_CONFIDENCE, schemas atualizados |
| `backend/app/api/routes/supermarkets.py` | Modificado — import + expansão de cidade em 4 pontos |
| `backend/app/api/routes/prices.py` | Modificado — helper _get_store_ids_for_city, source handling, respostas expandidas |
| `backend/alembic/versions/b2c3d4e5f6a7_add_price_source_fields.py` | Criado |
| `lib/domain/entities/price.dart` | Modificado — 3 campos novos |
| `lib/data/models/price_model.dart` | Modificado — JSON mapping dos 3 campos |
| `lib/data/models/price_model.freezed.dart` | Regenerado |
| `lib/data/models/price_model.g.dart` | Regenerado |
| `lib/domain/entities/price.freezed.dart` | Regenerado |

---

## Como testar

### Cidades adjacentes

```bash
# Selecionar "Cidade Ocidental" → deve retornar mercados de Valparaíso, Novo Gama, Luziânia, Brasília
curl "http://localhost:8000/api/v1/supermarkets?city=Cidade%20Ocidental"

# Selecionar "São Paulo" → deve incluir Guarulhos, Osasco, etc.
curl "http://localhost:8000/api/v1/supermarkets?city=S%C3%A3o%20Paulo"

# Cidade sem mapeamento → funciona normalmente (só a própria cidade)
curl "http://localhost:8000/api/v1/supermarkets?city=Natal"
```

### Preços com fonte

```bash
# Criar preço com source nfc_e → confidence_score = 100
curl -X POST "http://localhost:8000/api/v1/prices" \
  -H "Authorization: Bearer TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"product_id": "...", "supermarket_id": "...", "price": 5.99, "source": "nfc_e", "source_ref": "https://nfce.example.com/123"}'

# Criar preço sem source → default manual, confidence_score = 50
curl -X POST "http://localhost:8000/api/v1/prices" \
  -H "Authorization: Bearer TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"product_id": "...", "supermarket_id": "...", "price": 5.99}'
```

### Migration

```bash
cd backend
alembic upgrade head
```
