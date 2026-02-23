# Plano de Negócio – Melhorias na Lista de Mercados Próximos

**Objetivo:** Melhorar a experiência do cliente na seção "Promoções perto de você" e migrar de dados mock para dados reais.

---

## 1. Incluir Mercados Adjacentes

### Situação atual
- **Com GPS:** Filtra por raio (1–20 km) — mostra mercados dentro do raio.
- **Sem GPS (só cidade):** Mostra apenas mercados **da mesma cidade** cadastrada.

### O que falta
- **Adjacentes:** Incluir mercados de cidades vizinhas (ex.: Cidade Ocidental + Águas Lindas, Valparaíso, Luziânia).

### Como implementar
1. **Com GPS:** Já funciona — o raio inclui mercados de qualquer cidade dentro da área.
2. **Sem GPS (fallback por cidade):**
   - Criar tabela de **cidades adjacentes** (ex.: Cidade Ocidental → Águas Lindas, Valparaíso, Novo Gama).
   - Na busca por cidade, incluir `WHERE city IN (cidade_usuario, adjacente_1, adjacente_2, ...)`.
   - Alternativa: usar API de cidades próximas (ex.: Nominatim, Overpass) para descobrir adjacentes automaticamente.

---

## 2. Melhorias na Experiência do Cliente

| Melhoria | Impacto | Prioridade |
|----------|---------|------------|
| **Logos dos supermercados** | Mais reconhecimento e credibilidade | Alta |
| **Horário de funcionamento** | Menos frustração ao chegar fechado | Alta |
| **Redes sociais (Instagram, site)** | Confiança e acesso a promoções oficiais | Média |
| **Endereço e mapa** | Facilita ir ao mercado | Alta |
| **Telefone/WhatsApp** | Contato para delivery ou dúvidas | Média |
| **Fotos reais dos produtos** | Mais clareza nas ofertas | Alta |
| **Badge "Delivery disponível"** | Atende quem não quer ir presencialmente | Média |
| **Avaliação de outros usuários** | Ajuda na decisão | Média |

---

## 3. Substituir Dados Mockados por Reais

### 3.1 Fontes de dados possíveis

| Fonte | O que traz | Custo | Atualização |
|-------|------------|-------|-------------|
| **Google Places API** | Nome, endereço, foto, horário, site, telefone | Pago (créditos grátis) | Google atualiza |
| **Overpass (OpenStreetMap)** | Nome, tipo, coords | Grátis | Comunitária |
| **Instagram do mercado** | Fotos, promoções, horários | Grátis | Manual/IA |
| **Sites dos supermercados** | Promoções, preços, horários | Grátis | Scraping/IA |
| **Usuários (crowdsourcing)** | Preços, fotos, avaliações | Grátis | Contínua |
| **Parcerias com redes** | Dados oficiais (preços, promoções) | Negociável | Feed da rede |

### 3.2 Ferramentas sugeridas

| Ferramenta | Uso |
|------------|-----|
| **Google Places API** | Buscar loja por nome + cidade, obter foto, horário, site, telefone |
| **Nominatim / Overpass** | Geolocalização e POIs de supermercados |
| **Instagram Graph API** | Se o mercado tiver perfil público — posts recentes, biografia |
| **Puppeteer / Playwright** | Scraping de sites de promoções (respeitando termos de uso) |
| **Firebase / PostgreSQL** | Sua própria base para consolidar dados |
| **n8n / Zapier** | Automação para buscar e atualizar dados periodicamente |

---

## 4. Como Adicionar Logos dos Mercados

### Opção A: Campo no banco
- Adicionar coluna `logo_url` em `supermarkets`.
- Preencher via:
  - Google Places (foto do lugar)
  - Instagram (foto de perfil)
  - Upload manual (parcerias)

### Opção B: CDN com fallback
- Se `logo_url` existir → exibir imagem.
- Se não → manter círculo com iniciais (como hoje).

### Implementação no Flutter
```dart
// Se tiver logo
if (store.logoUrl != null && store.logoUrl!.isNotEmpty)
  Image.network(store.logoUrl!, fit: BoxFit.cover)
else
  // Círculo com inicial (atual)
  Text(initial)
```

### Onde conseguir logos
- **Google Places API** — `photo_reference` do lugar
- **Rede social** — foto de perfil do Instagram/Facebook
- **Site do mercado** — favicon ou logo na página
- **Cadastro manual** — parcerias com redes

---

## 5. Base de Dados Própria vs. APIs Externas

### Resumo

| Abordagem | Vantagens | Desvantagens |
|-----------|-----------|--------------|
| **Só APIs externas** | Menos manutenção, dados frescos | Custo, limite de chamadas, depende de terceiros |
| **Base própria** | Controle, preços crowdsourced, histórico | Precisa atualizar e manter |
| **Híbrido** | Melhor dos dois mundos | Mais complexo |

### Recomendação: **Híbrido**

1. **Base própria (PostgreSQL)** para:
   - Supermercados (nome, endereço, cidade, coords, logo_url, instagram, site, telefone)
   - Preços (crowdsourced pelos usuários)
   - Promoções inferidas (preço &lt; média)
   - Avaliações e favoritos

2. **APIs externas** para:
   - Enriquecer dados (Google Places → logo, horário, foto)
   - Buscar novos mercados (Overpass)
   - Validar ou complementar informações

---

## 6. Como Manter a Base Atualizada

### Estratégias

| Estratégia | Descrição | Frequência |
|------------|-----------|------------|
| **Crowdsourcing** | Usuários registram preços e correções | Contínua |
| **Jobs agendados** | Scripts buscam Google/Overpass para mercados novos | Semanal |
| **Webhooks / feeds** | Parcerias com redes enviam dados | Tempo real |
| **Scraping periódico** | Sites de promoções (com cuidado legal) | Diária |
| **Instagram / redes** | IA ou regras para extrair promoções de posts | Semanal |
| **Notificações** | "Mercado X atualizou horário" — dono ou usuário confirma | Sob demanda |

### Exemplo de fluxo
1. **Diário:** Atualizar promoções inferidas a partir dos preços crowdsourced.
2. **Semanal:** Job busca novos mercados via Overpass na área das cidades ativas.
3. **Mensal:** Enriquecer dados (Google Places) para mercados sem logo/horário.
4. **Contínuo:** Usuários adicionam preços → melhoram ranking e promoções.

---

## 7. Campos Sugeridos para a Tabela Supermarkets

```
- id, name, city, state, address (já existem)
- latitude, longitude (já existem)
- logo_url           -- URL da logo
- instagram_url      -- @mercadopopular
- website_url        -- site oficial
- phone              -- telefone
- opening_hours      -- JSON ou texto "Seg-Sab 7h-22h"
- has_delivery       -- boolean
- place_id_google    -- para não duplicar ao enriquecer
- last_enriched_at   -- quando foi última atualização via API
```

---

## 8. Próximos Passos (Ordem Sugerida)

1. **Mercados adjacentes** — Expandir busca por cidade para incluir vizinhas.
2. **Logos** — Adicionar `logo_url` e exibir quando existir.
3. **Enriquecimento via Google Places** — Script para preencher logo, horário, site, telefone.
4. **Redes sociais** — Campos `instagram_url`, `website_url` e links na tela do mercado.
5. **Parcerias** — Contatar redes locais para feed de promoções ou dados oficiais.

---

## 9. Considerações Legais e de Uso

- **Scraping:** Verificar termos de uso e robots.txt dos sites.
- **APIs:** Respeitar limites e políticas (Google, Instagram, etc.).
- **LGPD:** Tratar dados de usuários conforme a lei.
- **Imagens:** Usar apenas com direito de uso (APIs, licenças, permissão).

---

**Última atualização:** Fevereiro 2026
