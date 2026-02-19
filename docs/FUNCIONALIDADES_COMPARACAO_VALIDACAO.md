# 🛒 Funcionalidades: Comparação de Lista e Validação Inteligente

**Última atualização:** 13 de Fevereiro de 2026  
**Status:** ✅ Implementado

---

## 📋 Índice

1. [Comparação de Lista Completa](#comparação-de-lista-completa)
2. [Validação Inteligente de Preços](#validação-inteligente-de-preços)
3. [Como Funciona](#como-funciona)
4. [Benefícios](#benefícios)
5. [Próximos Passos](#próximos-passos)

---

## 🎯 Comparação de Lista Completa

### O Que É

Quando o usuário cria uma lista de compras com vários produtos, o app **calcula automaticamente qual supermercado oferece o melhor preço total** para comprar todos os itens da lista.

### Como Funciona

1. **Usuário cria lista** → Adiciona produtos (leite, arroz, feijão, etc.)
2. **App busca preços** → Para cada produto, busca o último preço confirmado em cada supermercado da cidade
3. **Calcula totais** → Soma o preço de todos os produtos por supermercado
4. **Mostra resultado** → Indica qual mercado tem o menor total e quanto o usuário pode economizar

### Exemplo Prático

**Lista de Compras:**
- Leite (2 unidades)
- Arroz (1 pacote)
- Feijão (1 pacote)
- Pão (1 unidade)

**Resultado:**

| Supermercado | Total | Status |
|--------------|-------|--------|
| 🥇 **Atacadão** | R$ 45,90 | **Melhor opção** |
| Extra | R$ 48,50 | +R$ 2,60 |
| Carrefour | R$ 47,20 | +R$ 1,30 |

**Economia:** R$ 2,60 (5,4% de economia)

### O Que É Mostrado

✅ **Card destacado** na página da lista mostrando:
- 🥇 Melhor mercado (nome)
- Total estimado (R$)
- Economia estimada (R$ e %)
- Percentual de cobertura (quantos produtos têm preço cadastrado)
- Link para ver todos os mercados comparados

### Endpoint da API

```
GET /shopping-lists/{listId}/best-market?city={cidade}
```

**Resposta:**
```json
{
  "best_market": {
    "id": "abc123",
    "name": "Atacadão",
    "city": "São Paulo",
    "total": 45.90,
    "items_count": 4,
    "coverage_percent": 100.0
  },
  "savings": 2.60,
  "savings_percent": 5.4,
  "all_markets": [
    {
      "supermarket": {"id": "abc123", "name": "Atacadão", "city": "São Paulo"},
      "total": 45.90,
      "items_count": 4,
      "coverage_percent": 100.0
    },
    {
      "supermarket": {"id": "def456", "name": "Extra", "city": "São Paulo"},
      "total": 48.50,
      "items_count": 4,
      "coverage_percent": 100.0
    }
  ],
  "items_details": [
    {
      "product_name": "Leite",
      "quantity": 2,
      "unit_price": 5.99,
      "subtotal": 11.98
    }
  ]
}
```

---

## 🛡️ Validação Inteligente de Preços

### O Problema

**Sabotagem de Preços:** Usuários mal-intencionados podem registrar preços falsos para:
- Prejudicar um supermercado específico
- Fazer outro mercado parecer mais barato
- Criar confusão nos dados

**Exemplo de sabotagem:**
- Leite normalmente custa R$ 5,99
- Usuário registra R$ 15,99 (preço falso)
- App mostra que mercado X está muito caro
- Usuários evitam mercado X baseado em dados falsos

### A Solução

**Validação Automática** que detecta preços suspeitos antes de usá-los nas comparações.

### Como Funciona

1. **Usuário registra preço** → Ex: R$ 15,99 para leite
2. **Sistema busca histórico** → Últimos 30 dias do mesmo produto/mercado
3. **Calcula estatísticas**:
   - Média dos preços anteriores
   - Desvio padrão
   - Percentual de diferença
4. **Valida preço**:
   - Se diferença > **30% da média** → Marca como suspeito
   - Se diferença > **2 desvios padrão** → Marca como suspeito
5. **Ação automática**:
   - Preço é salvo, mas marcado como `is_suspicious = true`
   - Preço **não aparece** nas comparações até ser confirmado
   - Sistema continua usando apenas preços confirmados

### Exemplo de Validação

**Histórico de preços (últimos 30 dias):**
- R$ 5,99
- R$ 6,20
- R$ 5,89
- R$ 6,10
- R$ 5,95

**Estatísticas:**
- Média: R$ 6,03
- Desvio padrão: R$ 0,12

**Novo preço registrado:** R$ 15,99

**Validação:**
- Diferença: R$ 15,99 - R$ 6,03 = R$ 9,96
- Percentual: 165% acima da média ❌
- Desvios padrão: 83 desvios padrão ❌

**Resultado:** Preço marcado como `is_suspicious = true` e `needs_review = true`

### Campos no Banco de Dados

```python
class Price:
    id: str
    product_id: str
    supermarket_id: str
    user_id: str
    price: float
    date: datetime
    
    # Novos campos de validação
    is_suspicious: bool = False      # Preço está fora do padrão?
    needs_review: bool = False       # Precisa revisão manual?
    confirmed_count: int = 0         # Quantos usuários confirmaram
    rejected_count: int = 0          # Quantos usuários rejeitaram
```

### Regras de Validação

| Condição | Ação |
|----------|------|
| Diferença > 30% da média | Marca como suspeito |
| Diferença > 2 desvios padrão | Marca como suspeito |
| Preço dentro do padrão | Marca como confirmado (`confirmed_count = 1`) |
| Preço suspeito | Não usado em comparações até confirmação |

### O Que Acontece com Preços Suspeitos

✅ **São salvos** no banco de dados  
✅ **Não aparecem** nas comparações de preços  
✅ **Não afetam** o cálculo do melhor mercado  
⚠️ **Aguardam confirmação** de outros usuários  
📊 **Podem ser revisados** manualmente por moderadores (futuro)

---

## 🔄 Como Funciona (Fluxo Completo)

### 1. Usuário Registra Preço

```
Usuário escaneia código de barras
    ↓
App pergunta: "Qual o preço aqui no Extra?"
    ↓
Usuário digita: R$ 15,99
    ↓
Sistema valida automaticamente
    ↓
[Se suspeito] Marca como is_suspicious = true
[Se normal] Marca como confirmado
    ↓
Preço salvo no banco
```

### 2. Usuário Cria Lista

```
Usuário adiciona produtos à lista
    ↓
App busca preços de cada produto
    ↓
Filtra apenas preços confirmados (is_suspicious = false)
    ↓
Calcula total por supermercado
    ↓
Mostra melhor mercado com economia
```

### 3. Comparação de Lista

```
GET /shopping-lists/{id}/best-market?city=São Paulo
    ↓
Busca itens da lista
    ↓
Para cada supermercado da cidade:
    - Busca último preço confirmado de cada produto
    - Soma totais
    ↓
Ordena por total (menor = melhor)
    ↓
Retorna melhor mercado + economia + todos os mercados
```

---

## ✨ Benefícios

### Para o Usuário

✅ **Decisão informada** → Sabe exatamente onde comprar mais barato  
✅ **Economia real** → Vê quanto pode economizar antes de ir ao mercado  
✅ **Confiança** → Sabe que os preços são validados e confiáveis  
✅ **Simplicidade** → Um card mostra tudo que precisa saber  

### Para o Sistema

✅ **Qualidade dos dados** → Preços falsos não afetam comparações  
✅ **Confiança dos usuários** → Sistema mais preciso = mais uso  
✅ **Escalabilidade** → Validação automática funciona sem intervenção manual  
✅ **Proteção** → Dificulta sabotagem de dados  

### Para os Supermercados

✅ **Transparência** → Preços reais são mostrados corretamente  
✅ **Proteção** → Não são prejudicados por preços falsos  
✅ **Competição justa** → Comparações baseadas em dados reais  

---

## 📊 Exemplos de Uso

### Cenário 1: Lista Completa com Preços

**Situação:** Usuário tem lista com 10 produtos, todos com preços cadastrados.

**Resultado:**
- ✅ Card mostra melhor mercado
- ✅ Economia calculada corretamente
- ✅ 100% de cobertura (todos produtos têm preço)

### Cenário 2: Lista Parcial

**Situação:** Usuário tem lista com 10 produtos, mas apenas 7 têm preços cadastrados.

**Resultado:**
- ✅ Card mostra melhor mercado (baseado nos 7 produtos)
- ⚠️ Mostra "70% dos produtos têm preço cadastrado"
- 💡 Sugere registrar preços dos produtos faltantes

### Cenário 3: Preço Suspeito Registrado

**Situação:** Usuário registra preço muito diferente (ex: R$ 20 para produto que custa R$ 5).

**Resultado:**
- ✅ Preço é salvo no banco
- ⚠️ Marcado como `is_suspicious = true`
- ❌ **Não aparece** nas comparações
- ✅ Outros usuários podem confirmar/rejeitar depois

### Cenário 4: Múltiplos Mercados

**Situação:** Cidade tem 5 supermercados cadastrados.

**Resultado:**
- ✅ Compara todos os 5 mercados
- ✅ Mostra ranking completo
- ✅ Usuário pode ver todos os totais
- ✅ Escolhe baseado em preço + localização

---

## 🚀 Próximos Passos

### Fase 1: Sistema de Confirmação (Em Desenvolvimento)

**Objetivo:** Permitir que usuários confirmem ou rejeitem preços suspeitos.

**Funcionalidades:**
- Botão "Confirmar preço" quando usuário vê preço suspeito
- Botão "Rejeitar preço" se preço estiver errado
- Após 3 confirmações → Preço deixa de ser suspeito
- Após 3 rejeições → Preço é removido ou marcado como inválido

**Endpoint:**
```
POST /prices/{priceId}/confirm
POST /prices/{priceId}/reject
```

### Fase 2: Gamificação

**Objetivo:** Incentivar usuários a confirmar/rejeitar preços.

**Funcionalidades:**
- Pontos por confirmar preço correto
- Pontos por rejeitar preço falso
- Badge "Validador de Preços"
- Ranking de validadores

### Fase 3: Notificações

**Objetivo:** Alertar quando preço suspeito é confirmado ou rejeitado.

**Funcionalidades:**
- Notificação quando preço que você registrou é confirmado
- Notificação quando preço que você registrou é rejeitado
- Notificação quando preço suspeito precisa de sua confirmação

### Fase 4: Moderação Manual

**Objetivo:** Permitir moderadores revisarem preços suspeitos.

**Funcionalidades:**
- Dashboard de preços suspeitos
- Ação manual: confirmar/rejeitar/remover
- Histórico de ações de moderação
- Relatórios de usuários que registram muitos preços suspeitos

---

## 🔧 Detalhes Técnicos

### Backend

**Arquivos modificados:**
- `backend/app/models/price.py` → Adicionados campos de validação
- `backend/app/schemas/price.py` → Atualizado schema
- `backend/app/api/routes/prices.py` → Validação automática
- `backend/app/api/routes/shopping_lists.py` → Endpoint de comparação

**Validação:**
```python
# Calcula média e desvio padrão
avg_price = sum(prices) / len(prices)
std_dev = sqrt(sum((p - avg_price)² for p in prices) / len(prices))

# Verifica se suspeito
is_suspicious = (
    abs(new_price - avg_price) / avg_price > 0.30 or
    abs(new_price - avg_price) > 2 * std_dev
)
```

**Comparação:**
```python
# Filtra apenas preços confirmados
latest_price = db.query(Price).filter(
    Price.product_id == product_id,
    Supermarket.id == market.id,
    Price.is_suspicious == False,  # Apenas confirmados
    Price.needs_review == False,
).order_by(desc(Price.date)).first()
```

### Frontend

**Arquivos modificados:**
- `lib/presentation/pages/shopping_list/shopping_list_detail_page.dart` → Card de melhor mercado
- `lib/data/datasources/remote/api_client.dart` → Novo endpoint

**Componente:**
```dart
class _BestMarketCard extends ConsumerWidget {
  // Busca melhor mercado via API
  // Mostra card com melhor opção + economia
  // Permite ver todos os mercados
}
```

---

## 📈 Métricas e KPIs

### Métricas de Qualidade

- **Taxa de preços suspeitos:** % de preços marcados como suspeitos
- **Taxa de confirmação:** % de preços suspeitos que são confirmados
- **Taxa de rejeição:** % de preços suspeitos que são rejeitados
- **Cobertura de preços:** % de produtos com pelo menos 1 preço confirmado

### Métricas de Uso

- **Uso de comparação:** Quantas vezes usuários consultam melhor mercado
- **Economia média:** Valor médio economizado por lista
- **Mercados comparados:** Quantos mercados são comparados por lista

### Métricas de Engajamento

- **Preços registrados:** Total de preços registrados por dia
- **Confirmações:** Total de confirmações/rejeições por dia
- **Usuários ativos:** Usuários que registram preços regularmente

---

## 🎯 Resumo

### O Que Foi Implementado

✅ **Comparação de lista completa** → Mostra melhor mercado para comprar tudo  
✅ **Validação inteligente** → Detecta e bloqueia preços falsos automaticamente  
✅ **Card visual** → Interface clara mostrando melhor opção e economia  
✅ **Proteção de dados** → Preços suspeitos não afetam comparações  

### Benefícios Principais

1. **Usuário economiza** → Sabe onde comprar mais barato
2. **Dados confiáveis** → Sistema valida preços automaticamente
3. **Proteção contra sabotagem** → Preços falsos são detectados e bloqueados
4. **Experiência melhor** → Decisão informada antes de ir ao mercado

### Próximas Melhorias

- Sistema de confirmação/rejeição por usuários
- Gamificação para validadores
- Notificações de preços suspeitos
- Dashboard de moderação

---

**Última atualização:** 13 de Fevereiro de 2026  
**Status:** ✅ Implementado e funcional
