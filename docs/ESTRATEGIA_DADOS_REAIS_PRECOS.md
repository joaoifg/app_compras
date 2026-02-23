# Estratégia de Dados Reais – EconomizaBR

> O dado não pode estar "morno", precisa ser **de hoje**. Estratégia completa para fontes, validação e arquitetura.

---

## 1. Fontes de Dados Reais

### 1.1 Nota Fiscal (NFC-e) – A Fonte da Verdade

O **QR Code da NFC-e** contém uma URL da SEFAZ. Cada estado tem o seu portal.

**O "hack" técnico:**
1. Usuário escaneia o QR Code da nota no app.
2. App extrai a URL e envia para o backend.
3. Backend (Puppeteer/Playwright) acessa o portal da SEFAZ estadual.
4. Faz parsing do HTML da nota → extrai CNPJ do mercado, produtos e preços pagos.

**Valor para o usuário:**
- Marca itens da lista como "comprados" automaticamente.
- Atualiza histórico de gastos.
- Preço validado na fonte (governo).

**Estados com portais de consulta:**
- RS (Nota Gaúcha)
- PR (Nota Paraná)
- PE
- Outros via SEFAZ estadual

---

### 1.2 Instagram – Onde as Promoções "Vivem"

Supermercados postam encartes em **Stories** e **Feed**.

**Pipeline:**
1. Lista de perfis de mercados da região.
2. Job agendado (n8n, Python) baixa posts/stories diariamente.
3. Filtra imagens que parecem encartes (muitos textos e preços).
4. Envia para **Vision AI** (Gemini 1.5 Flash, GPT-4o) com prompt:

   > *"Extraia desta imagem de encarte de supermercado todos os produtos e preços, retornando JSON: produto, medida (kg/un/pack), preço_regular, preço_oferta."*

**Vantagem:** Captura ofertas relâmpago que não estão em nenhum site.

**Ferramentas:** Apify, scripts próprios, scraping (não usar API oficial do Instagram — é limitada).

---

### 1.3 Crowdsourcing – Poder dos Usuários

**Incentivo imediato:**
- Gamificação (ranking, selos, moedas).
- Parcerias com mercados para trocar pontos por benefícios.
- **Scanner de Nota:** Em vez de digitar, usuário tira foto da nota → app lê QR Code e puxa itens/preços.

---

### 1.4 APIs e Marketplaces

| Fonte | O que oferece |
|-------|---------------|
| **Scanntech** | Processa bilhões em tickets de supermercados (B2B) |
| **Google Shopping API** | Preços de grandes redes (Carrefour, Pão de Açúcar, Extra) |
| **Sitemaps de mercados** | Crawlers nos sites de e-commerce (Atacadão, Sam's Club) para atualizar preços |

---

## 2. Score de Confiança (Validação Crowdsourced)

| Critério | Peso | Explicação |
|----------|------|------------|
| **Foto da Nota (NFC-e)** | 100% | Dado oficial, erro quase zero |
| **Foto da Etiqueta (OCR)** | 80% | IA leu foto da prateleira |
| **Digitação Manual** | 40% | Precisa confirmação de outro usuário |
| **Localização (GPS)** | +20% | Usuário dentro do mercado aumenta confiança |

---

## 3. Modelo de Dados Híbrido

### Tabela `products` (global)
- `ean_code` (código de barras – chave)
- `category_id`
- `brand`

### Tabela `prices` (dinâmica)
- `product_id`
- `store_id`
- `price`
- `source` (Enum: `nfc_e` | `instagram_ocr` | `user_input`)
- `is_promotion` (boolean)
- `captured_at` (timestamp)
- `confidence_score` (0–100)

**Desafio:** Nomenclatura varia (ex.: "Arroz Tio João" vs "Arroz T. Joao"). Usar EAN como chave e normalizar nomes com IA ou fuzzy matching.

---

## 4. O "Waze do Supermercado"

**Proposta de valor:**
1. Usuário sobe foto da nota fiscal → ganha pontos.
2. IA lê a nota e atualiza preços para todos.
3. App envia push: *"O arroz que você comprou ontem por R$ 25,00 caiu para R$ 19,00 no mercado X (confirmado por 5 usuários há 10 min)."*

**Funcionalidades avançadas:**
- **Otimizador de trajeto:** Lista de 20 itens → app calcula "Carrefour sozinho = R$ 200; Atacadão + Extra = R$ 165. Economia R$ 35 (17%)".
- **Alerta de ruptura:** "5 usuários informaram que o Leite Ninho está em falta no mercado X."

---

## 5. Próximos Passos Técnicos

### Prioridade 1: Parser de NFC-e (QR Code da Nota)
- Protótipo de leitura do QR Code no app.
- Backend recebe URL, acessa SEFAZ e extrai dados.
- Insere na tabela `prices` com `source = 'nfc_e'`.

### Prioridade 2: Scanner de Nota no App
- Tela "Enviar nota fiscal" com câmera.
- Detecta QR Code → extrai URL → envia para backend.
- Retorno: lista de produtos e preços para confirmar.

### Prioridade 3: Pipeline Instagram
- Lista de perfis de mercados por região.
- Job diário: baixa imagens, passa por Vision AI, insere ofertas.

---

## 6. Considerações Legais

- **Scraping SEFAZ:** Verificar termos de uso dos portais estaduais.
- **Instagram:** Respeitar políticas da plataforma; preferir dados públicos e uso comedido.
- **LGPD:** Tratar dados pessoais (CPF em notas) com cautela; anonimizar quando possível.

---

## 7. Resumo Executivo

| Fonte | Viabilidade | Impacto | Esforço |
|-------|-------------|---------|---------|
| NFC-e (QR Code) | Alta | Muito alto | Médio |
| Instagram + Vision AI | Média | Alto | Alto |
| Crowdsourcing (manual) | Alta | Médio | Baixo (já existe) |
| APIs (Google, Scanntech) | Média | Alto | Médio |

**Recomendação:** Começar pelo **parser de NFC-e** — é o divisor de águas para dados reais e confiáveis.

---

**Última atualização:** Fevereiro 2026
