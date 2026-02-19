# Supermercados Próximos – Descrição Completa

## 1. Visão geral

A funcionalidade **"Promoções perto de você"** (antiga "Supermercados próximos") mostra supermercados relevantes para o usuário, prioriza os que ele costuma usar e exibe atividade de preços recentes. O foco é ajudar a dona de casa a ver promoções e preços perto de casa.

---

## 2. Fluxo técnico

### 2.1 Dados utilizados

| Entidade | Descrição |
|----------|-----------|
| **Supermarket** | Loja com nome, endereço, cidade, lat/lng, rating, economia média |
| **Price** | Preço registrado (produto + supermercado + usuário + valor + data) |
| **StoreActivity** | Cada registro de preço gera uma atividade na loja (usada para "preços hoje") |
| **User** | Usuário com cidade de referência |

### 2.2 Endpoints

#### `GET /supermarkets/for-me` (autenticado)
- **Função:** Lista supermercados personalizada para o usuário logado.
- **Parâmetros:** `city`, `lat`, `lng`, `radius` (1–50 km), `sort` (score, distance, savings, activity).
- **Ordenação:**
  1. Mercados onde o usuário já registrou preços (ordenados por número de preços).
  2. Demais supermercados da base (cidade ou GPS).

#### `GET /supermarkets` (público)
- **Função:** Lista supermercados por cidade (fallback quando for-me falha).
- **Parâmetros:** `city`, `limit`.

#### `GET /supermarkets/nearby` (público)
- **Função:** Supermercados dentro do raio por coordenadas.
- **Parâmetros:** `lat`, `lng`, `radius`, `sort`.

#### `GET /supermarkets/{id}/activity` (público)
- **Função:** Atividade recente da loja (produtos/preços recentes).
- **Retorno:** Lista de preços com produto, valor, tempo e usuário.

### 2.3 Lógica de busca

1. **Com GPS (lat/lng):**
   - Calcula distância (Haversine) para supermercados com coordenadas.
   - Filtra pelo raio (padrão 10 km).
   - Se nenhum no raio → fallback para lista por cidade.

2. **Sem GPS ou fallback:**
   - Usa cidade do perfil (ou parâmetro).
   - Busca case-insensitive e sem acentos.

3. **Score (ranking):**
   - Economia média (até 40 pts).
   - Proximidade (até 30 pts).
   - Atividade (até 20 pts).
   - Avaliação (até 10 pts).

### 2.4 Atividade da loja

- **high:** ≥10 preços nas últimas 6h.
- **medium:** ≥3 preços nas últimas 24h.
- **low:** menos que isso.

---

## 3. Listas associadas aos supermercados

### 3.1 Lista de supermercados na home

- **Origem:** `GET /supermarkets/for-me` ou `GET /supermarkets?city=`.
- **Exibição:** Cards com nome, cidade, distância/score e badge "Onde você compra" (quando aplicável).
- **Ação:** Toque → página de atividade da loja.

### 3.2 Página de atividade da loja (`/supermarkets/{id}/activity`)

- **Conteúdo:**
  - Endereço.
  - Preços nas últimas 24h / hoje.
  - Lista de preços recentes (produto, valor, minutos atrás).

### 3.3 Melhor mercado para a lista de compras

- **Endpoint:** `GET /shopping-lists/{id}/best-market?city=`.
- **Função:** Compara o total da lista entre supermercados da cidade usando preços recentes (30 dias).
- **Retorno:** Melhor e pior mercado, economia em R$ e %.
- **Requisito:** Supermercados cadastrados na mesma cidade.

### 3.4 Fluxo de preços

1. Usuário registra preço (produto + supermercado + valor).
2. Backend cria `Price` e `StoreActivity`.
3. Preços suspeitos (muito fora da média) são marcados para revisão.
4. Preços confirmados entram em comparações e no “melhor mercado”.

---

## 4. Modelo de negócio para mais preços por dia

Objetivo: ter mais usuários registrando preços diariamente, gerando mais atividade nas lojas e valor para o app.

### 4.1 Gamificação

| Estratégia | Descrição | Impacto |
|------------|-----------|---------|
| **Pontos por preço** | 1 preço = X pontos; bônus por sequência de dias | Aumenta frequência |
| **Badges** | "Colaborador da semana", "100 preços", "5 lojas diferentes" | Engajamento |
| **Ranking** | Top contribuidores da cidade/semana | Competição saudável |
| **Níveis** | Bronze → Prata → Ouro conforme contribuições | Senso de progresso |

### 4.2 Incentivos no app

| Estratégia | Descrição | Impacto |
|------------|-----------|---------|
| **Desbloquear comparação** | Só mostra comparação completa se o usuário tiver contribuído | Incentiva primeira contribuição |
| **Destaque** | "Ajude a comunidade: registre 1 preço hoje" na home | Lembrete constante |
| **Recompensa por meta** | "Registre 5 preços e veja o melhor mercado para sua lista" | Meta curta e clara |
| **Notificações** | "Há 3 dias sem registrar preços – sua loja favorita precisa de você" | Retenção |

### 4.3 Incentivos offline / parcerias

| Estratégia | Descrição | Impacto |
|------------|-----------|---------|
| **Parceria com redes** | Convênios com supermercados (ex.: desconto para quem contribui) | Volumes maiores |
| **Promoções** | "Cadastre preços na loja X esta semana e concorra a vale-compras" | Picos de contribuição |
| **Influenciadores** | Dona de casa / economista falando do app | Adoção em massa |
| **Comunidades** | Grupos de bairro/cidade para trocar dicas e preços | Rede local |

### 4.4 Redução de fricção

| Estratégia | Descrição | Impacto |
|------------|-----------|---------|
| **Scanner rápido** | Registro em poucos toques após escanear o código de barras | Mais preços por visita |
| **OCR/IA** | Fotografar prateleira e o app extrair produto + preço | Menos digitação |
| **Modo "estou no mercado"** | Seleção de supermercado uma vez e fluxo otimizado para registrar vários preços | Sessões longas de contribuição |
| **Atalhos** | Widget ou notificação "Registrar preço agora" | Uso fora do fluxo principal |

### 4.5 Monetização compatível

| Modelo | Descrição |
|--------|-----------|
| **Premium** | Recursos extras (alertas, exportação, histórico) para assinantes |
| **B2B** | Venda de insights agregados para supermercados |
| **Cupons/afiliados** | Comissão em ofertas vinculadas a produtos/lojas |
| **Publicidade** | Anúncios de marcas/supermercados (com curadoria para não poluir) |

---

## 5. Resumo

- **Supermercados próximos:** Lista personalizada (prioriza onde o usuário compra e proximidade/cidade).
- **Listas ligadas:** Home (cards), página de atividade, melhor mercado para lista de compras.
- **Modelo de negócio para preços:** Gamificação, incentivos no app, parcerias, menos fricção e monetização B2C/B2B.
