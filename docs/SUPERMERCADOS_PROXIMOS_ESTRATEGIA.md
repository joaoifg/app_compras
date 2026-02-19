# 🗺️ Supermercados Próximos - Estratégia Completa

**Última atualização:** 13 de Fevereiro de 2026  
**Status:** 📋 Planejamento Estratégico

---

## 📋 Índice

1. [Visão Geral](#visão-geral)
2. [Google Maps API - Como Funciona](#google-maps-api)
3. [Arquitetura Recomendada](#arquitetura-recomendada)
4. [Modelo de Dados](#modelo-de-dados)
5. [Funcionalidades Principais](#funcionalidades-principais)
6. [Ranking Inteligente](#ranking-inteligente)
7. [Atividade em Tempo Real](#atividade-em-tempo-real)
8. [Privacidade e Permissões](#privacidade-e-permissões)
9. [Otimização e Custos](#otimização-e-custos)
10. [Roadmap de Implementação](#roadmap-de-implementação)

---

## 🎯 Visão Geral

### O Problema Atual

A seção "Supermercados Próximos" hoje mostra apenas:
- ✅ Nome
- ✅ Distância
- ✅ Avaliação
- ✅ "Economia média"

**Mas pode ser MUITO mais poderosa!**

### A Oportunidade

Transformar essa seção no **cérebro de decisão do EconomizaBR**:

🧠 **Mostrar o que está acontecendo AGORA em cada mercado**  
📍 **Usar localização do usuário para personalizar resultados**  
🔥 **Indicadores de atividade em tempo real**  
💰 **Ranking inteligente: melhor custo-benefício**  
🔄 **Atualização estilo Waze (colaborativa)**

---

## 🗺️ Google Maps API - Como Funciona

### APIs Necessárias

#### 1. **Google Places API (Nearby Search)**

**Endpoint:**
```
GET https://maps.googleapis.com/maps/api/place/nearbysearch/json
```

**Parâmetros:**
- `location=lat,lng` → Coordenadas do usuário
- `radius=2000` → Raio em metros (recomendado: 2000-5000m)
- `type=supermarket` → Tipo de estabelecimento
- `key=SUA_API_KEY` → Chave da API

**Exemplo de Requisição:**
```bash
GET https://maps.googleapis.com/maps/api/place/nearbysearch/json?location=-23.5505,-46.6333&radius=2000&type=supermarket&key=YOUR_API_KEY
```

**Resposta:**
```json
{
  "results": [
    {
      "place_id": "ChIJ...",
      "name": "Extra Supermercado",
      "vicinity": "Av. Paulista, 1000",
      "geometry": {
        "location": {
          "lat": -23.5505,
          "lng": -46.6333
        }
      },
      "rating": 4.2,
      "user_ratings_total": 150,
      "types": ["supermarket", "store", "point_of_interest"]
    }
  ]
}
```

**O que fazer com `place_id`:**
- ✅ Salvar no banco como identificador único da loja
- ✅ Usar para buscar detalhes adicionais depois
- ✅ Evitar duplicatas (mesma loja = mesmo place_id)

#### 2. **Google Places API (Place Details)**

Para buscar informações completas de uma loja específica:

```
GET https://maps.googleapis.com/maps/api/place/details/json?place_id=ChIJ...&key=YOUR_API_KEY
```

**Retorna:**
- Endereço completo
- Telefone
- Horário de funcionamento
- Fotos
- Website
- Mais informações

#### 3. **Google Geocoding API (Opcional)**

Para converter endereço em coordenadas:

```
GET https://maps.googleapis.com/maps/api/geocode/json?address=Rua+Exemplo&key=YOUR_API_KEY
```

---

## 🏗️ Arquitetura Recomendada

### Estratégia: Cache Inteligente

**❌ NÃO fazer:**
- Consultar Google Maps toda vez que usuário abre o app
- Depender 100% do Google para sempre

**✅ FAZER:**
- Cachear supermercados no banco próprio
- Atualizar via Google 1x por dia por região
- Usar GPS apenas para filtrar/ordenar resultados
- Google vira apenas fonte de novos mercados

### Fluxo Ideal

```
┌─────────────────┐
│  Usuário abre   │
│      app        │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ App pede        │
│ permissão GPS   │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ App envia       │
│ lat/lng para    │
│ backend         │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Backend busca   │
│ supermercados   │
│ no banco        │
│ (raio 5km)      │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Calcula:        │
│ - Distância     │
│ - Economia      │
│ - Atividade     │
│ - Score         │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Retorna ranking │
│ ordenado        │
└─────────────────┘
```

### Atualização Periódica (Background Job)

```
┌─────────────────┐
│ Job diário      │
│ (1x por dia)    │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Para cada       │
│ região:         │
│ - Consulta      │
│   Google Places │
│ - Atualiza      │
│   banco         │
└─────────────────┘
```

---

## 📊 Modelo de Dados

### Tabela: `supermarkets` (Atualizada)

```sql
CREATE TABLE supermarkets (
    id VARCHAR PRIMARY KEY,
    place_id VARCHAR UNIQUE,              -- ID do Google Places
    name VARCHAR NOT NULL,
    address VARCHAR,
    city VARCHAR NOT NULL,
    state VARCHAR,
    latitude FLOAT,
    longitude FLOAT,
    rating FLOAT,
    user_ratings_total INTEGER DEFAULT 0,
    phone VARCHAR,
    website VARCHAR,
    opening_hours JSONB,                   -- Horários de funcionamento
    photo_url VARCHAR,
    
    -- Métricas calculadas
    average_savings FLOAT DEFAULT 0,        -- Economia média
    total_prices_count INTEGER DEFAULT 0,  -- Total de preços registrados
    last_activity_at TIMESTAMP,            -- Última atividade
    
    -- Cache
    last_google_update TIMESTAMP,          -- Última atualização do Google
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_supermarkets_location ON supermarkets(latitude, longitude);
CREATE INDEX idx_supermarkets_city ON supermarkets(city);
CREATE INDEX idx_supermarkets_place_id ON supermarkets(place_id);
```

### Tabela: `store_activity` (Nova)

```sql
CREATE TABLE store_activity (
    id VARCHAR PRIMARY KEY,
    store_id VARCHAR REFERENCES supermarkets(id),
    product_id VARCHAR REFERENCES products(id),
    price_id VARCHAR REFERENCES prices(id),
    user_id VARCHAR REFERENCES users(id),
    
    price FLOAT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    
    -- Para queries rápidas
    activity_date DATE GENERATED ALWAYS AS (DATE(created_at)) STORED
);

CREATE INDEX idx_store_activity_store_date ON store_activity(store_id, activity_date DESC);
CREATE INDEX idx_store_activity_created ON store_activity(created_at DESC);
```

**Por que essa tabela?**
- ✅ Histórico rápido de atividade por loja
- ✅ Queries otimizadas para "últimas 24h"
- ✅ Separação de concerns (preços vs. atividade)
- ✅ Facilita análises futuras

### Tabela: `user_locations` (Opcional - Privacidade)

```sql
CREATE TABLE user_locations (
    id VARCHAR PRIMARY KEY,
    user_id VARCHAR REFERENCES users(id),
    latitude FLOAT NOT NULL,
    longitude FLOAT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    
    -- Expira após 24h (privacidade)
    expires_at TIMESTAMP DEFAULT (NOW() + INTERVAL '24 hours')
);

CREATE INDEX idx_user_locations_user ON user_locations(user_id, created_at DESC);
```

**Uso:** Cachear localização do usuário para não pedir GPS toda vez.

---

## 🚀 Funcionalidades Principais

### 1. Buscar Supermercados Próximos

**Endpoint:**
```
GET /supermarkets/nearby?lat=-23.5505&lng=-46.6333&radius=5000
```

**Lógica:**
1. Recebe coordenadas do usuário
2. Busca supermercados no raio especificado
3. Calcula distância para cada um
4. Calcula métricas (economia, atividade)
5. Aplica ranking inteligente
6. Retorna ordenado

**Resposta:**
```json
{
  "supermarkets": [
    {
      "id": "abc123",
      "name": "Extra Supermercado",
      "distance_km": 1.2,
      "distance_m": 1200,
      "address": "Av. Paulista, 1000",
      "rating": 4.2,
      "average_savings": 12.50,
      "activity_status": "high",           // high | medium | low
      "prices_today": 18,
      "last_activity_minutes_ago": 30,
      "score": 85.5,                      // Score de ranking
      "rank": 1                           // Posição no ranking
    }
  ],
  "user_location": {
    "lat": -23.5505,
    "lng": -46.6333
  }
}
```

### 2. Atividade Recente por Loja

**Endpoint:**
```
GET /supermarkets/{storeId}/activity?hours=24
```

**Resposta:**
```json
{
  "store": {
    "id": "abc123",
    "name": "Extra Supermercado"
  },
  "activity": [
    {
      "product_name": "Leite Integral",
      "price": 4.99,
      "minutes_ago": 30,
      "user_name": "João S."
    },
    {
      "product_name": "Arroz 5kg",
      "price": 18.90,
      "minutes_ago": 120,
      "user_name": "Maria L."
    }
  ],
  "summary": {
    "total_prices_24h": 18,
    "total_prices_today": 23,
    "last_activity": "2026-02-13T14:30:00Z"
  }
}
```

### 3. Indicador de Atualização

**Status da Loja:**

| Status | Critério | Ícone | Cor |
|--------|---------|-------|-----|
| 🔥 **Alta atividade** | >10 preços nas últimas 6h | 🔥 | Verde |
| ⚠️ **Média atividade** | 3-10 preços nas últimas 24h | ⚠️ | Amarelo |
| ⛔ **Baixa atividade** | <3 preços nas últimas 24h | ⛔ | Cinza |

**Cálculo:**
```python
def get_activity_status(store_id, db):
    # Preços nas últimas 6 horas
    recent_6h = count_prices_last_hours(store_id, 6)
    
    # Preços nas últimas 24 horas
    recent_24h = count_prices_last_hours(store_id, 24)
    
    if recent_6h >= 10:
        return "high"
    elif recent_24h >= 3:
        return "medium"
    else:
        return "low"
```

---

## 🧠 Ranking Inteligente

### Fórmula de Score

**Objetivo:** Rankear supermercados por **melhor custo-benefício**.

**Fórmula:**
```python
score = (
    economia_media * 0.4 +           # 40% - Economia
    (100 - distancia_km * 10) * 0.3 + # 30% - Proximidade (inversa)
    atividade_score * 0.2 +          # 20% - Atualização
    rating * 10 * 0.1                # 10% - Avaliação
)
```

**Exemplo:**

| Mercado | Economia | Distância | Atividade | Rating | Score |
|---------|----------|-----------|-----------|--------|-------|
| Atacadão | R$ 18 | 5 km | Alta | 4.5 | 72.5 |
| Extra | R$ 12 | 1.2 km | Alta | 4.2 | **85.2** 🥇 |
| Carrefour | R$ 8 | 2 km | Média | 4.0 | 68.0 |

**Cálculo do Extra:**
- Economia: 12 × 0.4 = 4.8
- Proximidade: (100 - 1.2 × 10) × 0.3 = 26.4
- Atividade: 10 × 0.2 = 2.0
- Rating: 4.2 × 10 × 0.1 = 4.2
- **Total: 37.4** (normalizado para 0-100 = 85.2)

### Tipos de Ranking

#### 1. **Melhor Custo-Benefício** (Padrão)
- Combina economia + distância + atividade
- Mostra: 🥇 Melhor opção

#### 2. **Mais Próximo**
- Ordena por distância
- Mostra: 🥈 Mais próximo

#### 3. **Maior Economia**
- Ordena por economia média
- Mostra: 🥉 Maior economia

#### 4. **Mais Atualizado**
- Ordena por atividade recente
- Mostra: 🔥 Mais atualizado

---

## 🔄 Atividade em Tempo Real

### O Que Mostrar

Quando usuário clica em um supermercado:

```
┌─────────────────────────────────┐
│ Extra Supermercado              │
│ 📍 1.2 km                       │
│ ⭐ 4.2 (150 avaliações)         │
│                                 │
│ 🔥 Atividade Recente            │
│ ─────────────────────────────  │
│                                 │
│ 🥛 Leite Integral               │
│    R$ 4,99 • há 30 minutos     │
│    por João S.                  │
│                                 │
│ 🍚 Arroz 5kg                    │
│    R$ 18,90 • há 2 horas       │
│    por Maria L.                 │
│                                 │
│ 🫘 Feijão 1kg                   │
│    R$ 8,50 • há 1 hora         │
│    por Pedro A.                 │
│                                 │
│ 📊 18 preços registrados hoje   │
│ 🟢 Atualizado há 30 minutos    │
└─────────────────────────────────┘
```

### Benefícios

✅ **Sensação de tempo real** → Usuário vê que dados são atuais  
✅ **Confiança** → Vê que outros usuários estão usando  
✅ **Engajamento** → Incentiva usuário a também registrar preços  
✅ **Transparência** → Mostra de onde vêm os dados  

---

## 🔐 Privacidade e Permissões

### Boas Práticas

#### 1. **Pedir Permissão Explicando Por Quê**

```dart
// Explicação antes de pedir permissão
"O EconomizaBR precisa da sua localização para:
• Mostrar supermercados próximos
• Calcular distâncias
• Personalizar recomendações

Sua localização NÃO é compartilhada com outros usuários."
```

#### 2. **Permitir Usar App Sem GPS**

✅ **Funcionalidade sem GPS:**
- Buscar supermercados por cidade
- Ver comparações de preços
- Criar listas
- Registrar preços

⚠️ **Funcionalidade com GPS:**
- Supermercados próximos
- Ranking por distância
- Notificações de ofertas próximas

#### 3. **Não Armazenar Localização Permanentemente**

- ✅ Cachear apenas por 24h
- ✅ Não compartilhar com terceiros
- ✅ Permitir deletar dados de localização
- ✅ Explicar claramente o uso

#### 4. **Geofencing (Futuro)**

Quando usuário está dentro de 100m da loja:

```
┌─────────────────────────────────┐
│ 🔔 Notificação Leve             │
│                                 │
│ Está no Extra?                 │
│ Quer atualizar preços?          │
│                                 │
│ [Agora] [Depois] [Não mostrar] │
└─────────────────────────────────┘
```

**Sem ser invasivo:**
- Apenas quando próximo da loja
- Opção de "Não mostrar novamente"
- Não bloquear uso do app

---

## 💰 Otimização e Custos

### Google Maps API - Custos

**Cota Gratuita (mensal):**
- Places API (Nearby Search): 1.000 requisições/mês
- Places API (Details): 1.000 requisições/mês
- Geocoding: 40.000 requisições/mês

**Após cota gratuita:**
- Places API: ~$17 por 1.000 requisições
- Geocoding: ~$5 por 1.000 requisições

### Estratégias de Redução de Custos

#### 1. **Cache Agressivo**

✅ **Salvar supermercados no banco próprio**
- Consultar Google apenas para novos mercados
- Atualizar via job diário (não em tempo real)
- Usar banco próprio para 99% das requisições

**Economia:** De 10.000 requisições/dia → 100 requisições/dia

#### 2. **Atualização Periódica**

✅ **Job diário por região**
- Agrupar por cidade/região
- Consultar Google 1x por dia por região
- Atualizar apenas mercados existentes

**Exemplo:**
- São Paulo: 1 requisição/dia
- Rio de Janeiro: 1 requisição/dia
- Total: ~100 requisições/dia (vs. 10.000)

#### 3. **Usuários Colaboram**

✅ **Usuários cadastram novos mercados**
- Formulário simples: nome + endereço
- Backend valida e completa dados via Google
- Reduz necessidade de busca automática

#### 4. **Cálculo de Custo Estimado**

**Cenário: 10.000 usuários ativos**

**Sem cache:**
- 10.000 usuários × 1 requisição/dia = 10.000/dia
- 300.000 requisições/mês
- Custo: ~$5.100/mês ❌

**Com cache:**
- 100 requisições/dia (atualização periódica)
- 3.000 requisições/mês
- Custo: ~$51/mês ✅

**Economia: 99% de redução de custos**

---

## 📈 Roadmap de Implementação

### Fase 1: Base (Semana 1-2)

**Backend:**
- [ ] Criar tabela `store_activity`
- [ ] Adicionar campos de localização em `supermarkets`
- [ ] Endpoint: `GET /supermarkets/nearby`
- [ ] Função: calcular distância (Haversine)
- [ ] Função: calcular atividade por loja

**Frontend:**
- [ ] Pedir permissão de localização
- [ ] Usar `geolocator` package
- [ ] Tela: Lista de supermercados próximos
- [ ] Mostrar distância e economia

**Resultado:** Supermercados próximos funcionando básico

---

### Fase 2: Atividade (Semana 3-4)

**Backend:**
- [ ] Endpoint: `GET /supermarkets/{id}/activity`
- [ ] Endpoint: `POST /store-activity` (ao registrar preço)
- [ ] Função: calcular status de atividade
- [ ] Indicadores: alta/média/baixa atividade

**Frontend:**
- [ ] Tela: Detalhes do supermercado
- [ ] Mostrar atividade recente (últimas 24h)
- [ ] Indicador visual de atualização
- [ ] Lista de últimos preços registrados

**Resultado:** Usuário vê o que está acontecendo em cada loja

---

### Fase 3: Ranking (Semana 5-6)

**Backend:**
- [ ] Fórmula de score inteligente
- [ ] Endpoint: `GET /supermarkets/nearby?sort=score`
- [ ] Múltiplos tipos de ranking
- [ ] Cache de scores calculados

**Frontend:**
- [ ] Ranking visual (🥇🥈🥉)
- [ ] Filtros: melhor preço, mais próximo, mais atualizado
- [ ] Card destacado: "Melhor opção"
- [ ] Comparação lado a lado

**Resultado:** Ranking inteligente ajuda na decisão

---

### Fase 4: Google Maps Integration (Semana 7-8)

**Backend:**
- [ ] Integração com Google Places API
- [ ] Job diário: atualizar supermercados
- [ ] Salvar `place_id` e dados do Google
- [ ] Cache inteligente (evitar requisições desnecessárias)

**Frontend:**
- [ ] Mapa mostrando supermercados (opcional)
- [ ] Navegação via Google Maps
- [ ] Mostrar horários de funcionamento
- [ ] Mostrar fotos da loja

**Resultado:** Integração completa com Google Maps

---

### Fase 5: Geofencing (Semana 9-10)

**Backend:**
- [ ] Endpoint: Detectar proximidade de loja
- [ ] Sistema de notificações push
- [ ] Histórico de visitas (opcional)

**Frontend:**
- [ ] Detecção de proximidade em background
- [ ] Notificação leve quando próximo
- [ ] "Está no mercado? Atualize preços"
- [ ] Modo "Estou aqui" para facilitar registro

**Resultado:** Atualização estilo Waze

---

## 🎨 UX Ideal da Seção

### Tela: Supermercados Próximos

```
┌─────────────────────────────────────┐
│ 🗺️ Supermercados Próximos           │
│                                     │
│ 📍 Sua localização: Ativada        │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ 🥇 Extra Supermercado           │ │
│ │ 📍 1.2 km                       │ │
│ │ 🔥 18 preços hoje               │ │
│ │ 💰 Economia média: R$ 12       │ │
│ │ 🟢 Atualizado há 30 min        │ │
│ │                                 │ │
│ │ [Ver detalhes] [Ver no mapa]    │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ 🥈 Atacadão                      │ │
│ │ 📍 2.5 km                       │ │
│ │ ⚠️ 5 preços hoje                │ │
│ │ 💰 Economia média: R$ 18        │ │
│ │ 🟡 Atualizado há 3 horas       │ │
│ └─────────────────────────────────┘ │
│                                     │
│ [Filtros: Melhor preço | Próximo]  │
└─────────────────────────────────────┘
```

### Tela: Detalhes do Supermercado

```
┌─────────────────────────────────────┐
│ ← Extra Supermercado                │
│                                     │
│ 📍 Av. Paulista, 1000               │
│    1.2 km de você                   │
│ ⭐ 4.2 (150 avaliações)            │
│                                     │
│ 🔥 Atividade Recente                │
│ ─────────────────────────────────── │
│                                     │
│ 🥛 Leite Integral                   │
│    R$ 4,99 • há 30 minutos         │
│    por João S.                      │
│                                     │
│ 🍚 Arroz 5kg                        │
│    R$ 18,90 • há 2 horas           │
│    por Maria L.                     │
│                                     │
│ 📊 18 preços registrados hoje       │
│ 🟢 Atualizado há 30 minutos        │
│                                     │
│ [Ver todos os preços]               │
│ [Ver no mapa]                       │
│ [Comparar com outros mercados]      │
└─────────────────────────────────────┘
```

---

## 🔥 Diferenciais Competitivos

### O Que Isso Cria

1. **Autoridade** → App mostra dados em tempo real
2. **Confiança** → Usuário vê atividade real de outros usuários
3. **Engajamento** → Incentiva contribuição (efeito Waze)
4. **Decisão informada** → Ranking inteligente ajuda escolha
5. **Experiência única** → Nenhum app de supermercado faz isso

### Comparação com Concorrentes

| Feature | EconomizaBR | Concorrentes |
|---------|-------------|--------------|
| Preços atualizados | ✅ Tempo real | ⚠️ Dados antigos |
| Atividade por loja | ✅ Mostra | ❌ Não mostra |
| Ranking inteligente | ✅ Custo-benefício | ⚠️ Apenas preço |
| Localização | ✅ GPS + Personalizado | ⚠️ Apenas cidade |
| Transparência | ✅ Mostra fonte | ❌ Dados opacos |

---

## 📊 Métricas de Sucesso

### KPIs Principais

1. **Engajamento:**
   - % de usuários que usam "Supermercados próximos"
   - Tempo médio na seção
   - Taxa de clique em "Ver detalhes"

2. **Atividade:**
   - Preços registrados por loja/dia
   - Lojas com alta atividade (>10 preços/dia)
   - Tempo médio desde última atualização

3. **Decisão:**
   - % de usuários que escolhem mercado baseado no ranking
   - Economia média por usuário
   - Taxa de conversão (ver ranking → ir ao mercado)

4. **Qualidade:**
   - Precisão das distâncias
   - Atualização dos dados do Google
   - Satisfação dos usuários com recomendações

---

## 🚀 Conclusão

### O Que Foi Planejado

✅ **Arquitetura completa** → Cache inteligente + Google Maps  
✅ **Modelo de dados** → Store activity + Localização  
✅ **Ranking inteligente** → Custo-benefício otimizado  
✅ **Atividade em tempo real** → Transparência e engajamento  
✅ **Privacidade** → Permissões claras e opcionais  
✅ **Otimização** → 99% de redução de custos  

### Próximos Passos

1. **Implementar Fase 1** → Base funcionando
2. **Testar com usuários** → Validar UX
3. **Iterar** → Melhorar ranking e atividade
4. **Escalar** → Adicionar Google Maps e geofencing

### Impacto Esperado

🎯 **Usuário entra no app antes de sair de casa**  
🎯 **Decide onde ir baseado em dados reais**  
🎯 **Vai ao mercado**  
🎯 **Atualiza preços**  
🎯 **Ecossistema gira**  

**Isso é muito mais valioso que OCR!** 🚀

---

**Última atualização:** 13 de Fevereiro de 2026  
**Status:** 📋 Pronto para implementação
