# Solução Completa — Supermercados Próximos

Documento que consolida problemas, estratégia e plano de implementação.

---

## 1. Problemas e Soluções

### 1.1 Lojas sem lat/lng

**Problema:** Lojas sem coordenadas não aparecem no modo GPS.

**Soluções:**
1. Tornar lat/lng obrigatório em novos cadastros
2. Script de geocodificação (Google Geocoding ou OpenStreetMap Nominatim) para preencher coordenadas existentes
3. Fallback automático para cidade (já implementado)

**SQL para diagnosticar:**
```sql
SELECT id, name, city FROM supermarkets WHERE latitude IS NULL OR longitude IS NULL;
```

---

### 1.2 Raio muito pequeno

**Problema:** Raio padrão 10 km pode excluir lojas em cidades grandes.

**Soluções:**
1. Aumentar raio padrão para 20 km
2. Auto-expansão: se vazio com 20 km → tentar 30 km
3. Estratégia principal: **buscar sempre por cidade** e ordenar por distância (não filtrar por raio)

---

### 1.3 Nova estratégia de busca (prioritária)

**Hoje:** GPS → filtrar por raio → fallback cidade

**Recomendado:**
1. **Sempre buscar por cidade** (`WHERE city = :city`)
2. Calcular distância para cada loja (se tiver GPS)
3. Adicionar campo `distance_km`
4. **Ordenar** por score (promoções, economia, proximidade, atividade)
5. **Não filtrar** por raio — mostrar todas da cidade, ranqueadas

**Vantagem:** Usuário vê todas as opções da cidade, ordenadas pela relevância.

---

### 1.4 Mostrar o que está barato em cada mercado

**Hoje:** Só economia média genérica.

**Recomendado:**
- Média da cidade por produto (últimos 30 dias)
- Comparar preço da loja com média
- Se `preço_loja < média_cidade * 0.90` → promoção inferida
- Exibir: "5 promoções hoje", "Leite R$ 4,99 (-12%)"

**Cálculo:**
```sql
-- Média da cidade por produto
SELECT product_id, AVG(price) as avg_city
FROM prices p
JOIN supermarkets s ON p.supermarket_id = s.id
WHERE s.city = :city AND p.date >= NOW() - INTERVAL '30 days'
  AND p.is_suspicious = false
GROUP BY product_id;
```

---

### 1.5 Status de atualização e promoção

**Regras de atualização:**

| Status | Condição |
|--------|----------|
| 🔥 Muito atualizado | Último preço ≤ 6h |
| 🟢 Atualizado hoje | Último preço ≤ 24h |
| ⚠️ Atualizado recentemente | ≤ 3 dias |
| ⛔ Antigo | > 3 dias |

**Regra de promoção inferida:**
- Se `preço_atual < média_30_dias - 10%` → 🔥 Em promoção
- Promoção "dura" enquanto não houver preço maior registrado

---

### 1.6 Tecnologias para pegar mercados

| Opção | Uso recomendado | Custo |
|-------|-----------------|-------|
| **Banco próprio** | Busca do dia a dia (Haversine ou PostGIS) | Baixo |
| **Google Places API** | Popular base inicial (Nearby Search) | Médio |
| **OpenStreetMap (Overpass)** | Completar base, alternativa gratuita | Baixo |
| **geolocator** (Flutter) | Obter lat/lng do usuário | Já usa |

**Estratégia recomendada:**
1. Google Places ou OSM **uma vez** para popular supermercados
2. Salvar tudo no banco com lat/lng
3. Buscar **apenas no banco** (Haversine ou PostGIS)
4. Nunca consultar Google/OSM em toda requisição

---

## 2. Melhorias de stack

### 2.1 PostGIS (opcional, mas recomendado)

Em vez de Haversine em Python:
```sql
SELECT *, ST_Distance(geom, ST_MakePoint(:lng, :lat)::geography) / 1000 as distance_km
FROM supermarkets
WHERE ST_DWithin(geom, ST_MakePoint(:lng, :lat)::geography, :radius_meters)
ORDER BY distance_km;
```

- Mais rápido
- Índices espaciais
- Escala melhor

### 2.2 Índice em lat/lng

```sql
CREATE INDEX idx_supermarkets_location ON supermarkets (latitude, longitude);
CREATE INDEX idx_supermarkets_city ON supermarkets (city);
```

### 2.3 Cache de ranking (Redis)

- Calcular ranking a cada 5–10 minutos
- Cachear resultado por cidade
- Evitar recálculo em toda requisição

---

## 3. Nova fórmula de score

**Atual:**
- Economia 40 + Proximidade 30 + Atividade 20 + Rating 10

**Recomendada:**
```
score = (promo_products * 4) + (economia_media * 2) + (atividade * 1.5) - (distance_km * 1.2)
```

Promoções reais pesam mais que média genérica.

---

## 4. UX recomendada

### 4.1 Lista de supermercados (top 3 destacados)

```
🥇 Carrefour — 1,2 km
   🔥 5 promoções hoje | 🟢 Atualizado há 20 min
   [Ver ofertas]

🥈 Extra — 2,1 km
   🔥 3 promoções | ⚠️ Última atualização há 2 dias
   [Ver ofertas]

🥉 Pão de Açúcar — 3,5 km
   🟢 Atualizado hoje | 2 promoções
   [Ver ofertas]
```

### 4.2 Dentro da loja

```
Leite Integral — R$ 4,99
🔥 Promoção (-15%) | Atualizado há 2h

Feijão 1kg — R$ 8,50
🟢 Atualizado hoje

Arroz 5kg — R$ 22,90
⚠️ Último registro há 4 dias
```

---

## 5. Plano de implementação (prioridades)

### Fase 1 — Estabilizar busca (curto prazo)
1. [ ] Buscar sempre por cidade primeiro; ordenar por score
2. [ ] Raio padrão 20 km; auto-expansão para 30 km se vazio
3. [ ] Garantir fallback para cidade
4. [ ] Índices em `(latitude, longitude)` e `city`

### Fase 2 — Promoções inferidas
1. [ ] View ou query: média da cidade por produto (30 dias)
2. [ ] Marcar produto como promoção se preço < média - 10%
3. [ ] Contar "promoções ativas" por loja
4. [ ] Ajustar score para priorizar lojas com promoções

### Fase 3 — Status de atualização
1. [ ] Campos `last_updated_at`, `update_status` (hoje, 3 dias, antigo)
2. [ ] Badges na UI: 🔥 Muito atualizado, 🟢 Hoje, ⚠️ Recente, ⛔ Antigo
3. [ ] Exibir "Atualizado há X horas/dias"

### Fase 4 — Escala e performance
1. [ ] Avaliar migração para PostGIS
2. [ ] Cache de ranking (Redis ou similar)
3. [ ] Script de geocodificação para lojas sem lat/lng

### Fase 5 — Base de supermercados
1. [ ] Script para importar de Google Places ou OSM
2. [ ] Fluxo para usuários sugerirem supermercados
3. [ ] Validação de coordenadas em novos cadastros

---

## 6. Resumo executivo

| Aspecto | Situação atual | Solução |
|---------|----------------|---------|
| Busca | Filtro por raio → fallback cidade | Buscar por cidade → ordenar por score |
| Promoções | Só economia média | Inferir promoção por diferença % da média |
| Atualização | Básico | Badges por tempo (6h, 24h, 3 dias) |
| Dados de mercado | Banco próprio | Manter; popular com Google/OSM uma vez |
| Distância | Haversine manual | Avaliar PostGIS para escalar |
| Cache | Nenhum | Redis para ranking pré-calculado |

**Prioridade imediata:** Fase 1 (busca por cidade + ordenação) + Fase 2 (promoções inferidas).
