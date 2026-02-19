# EconomizaBR – Visão completa: negócio, o que já tem e o que pode ter

Documento único de referência: negócio, funcionalidades atuais, roadmap de possibilidades e ideias com IA.

---

# Parte 1 – O que o app faz (negócio)

## Proposta de valor

O **EconomizaBR** é um app de **economia no supermercado** que ajuda o usuário a:

1. **Organizar** o que precisa comprar (listas de compras)
2. **Registrar e comparar preços** (por produto e por estabelecimento)
3. **Decidir** com base em histórico e comparação (onde comprar, quando comprar)

Em uma frase: *organize, compare e economize no supermercado.*

---

## Público-alvo

| Segmento | Descrição |
|----------|------------|
| **Principal** | Pessoas que fazem compras semanais ou mensais em supermercado e querem controlar gastos |
| **Secundário** | Famílias que planejam listas antes de ir ao mercado |
| **Complementar** | Quem quer evitar compras por impulso e saber “onde está mais barato” |
| **Futuro** | Usuários que buscam decisões guiadas por dados (histórico, tendência, alertas) |

---

## Problemas que o app resolve

| Problema | Como o app ajuda |
|----------|-------------------|
| **Desorganização** | “Esqueci de anotar o que precisava” → Listas sempre à mão, com itens manuais e busca |
| **Falta de referência de preço** | “Não sei se está caro ou barato” → Histórico e comparação por produto e supermercado |
| **Comparação manual** | “Preciso anotar em vários lugares” → Um lugar para registrar e comparar preços |
| **Gasto invisível** | “Gasto sem saber quanto foi por categoria ou no mês” → Total por lista, histórico e (futuro) resumos e metas |
| **Esquecer ofertas** | “Perdi a promoção” → (Futuro) Alertas de preço e preço comunitário |

---

## Posicionamento

**Frase de posicionamento:**  
*“Seu analista de preços e listas de compras – organize, compare e economize no supermercado.”*

**Diferenciais desejados:**  
- Foco em **listas + preços** no mesmo app (não só lista ou só cupom).  
- **Dados do usuário** (histórico, listas) para sugerir onde comprar e quando.  
- (Futuro) **Inteligência** para estimar totais, sugerir itens e alertar sobre preços.

---

# Parte 2 – O que já existe (inventário completo)

## 2.1 Autenticação e conta

| Funcionalidade | Onde está | Observação |
|----------------|-----------|------------|
| Login com email e senha | App + Firebase | Fluxo completo |
| Cadastro com email e senha | App + Firebase | Nome, email, cidade, etc. |
| Login com Google | App + Firebase | Web e Android |
| Registro automático no backend ao primeiro login | App + API | Se usuário não existe no banco, chama POST /auth/register |
| Perfil: nome, cidade | App + API | Exibição e edição (PUT /auth/me) |
| Tema claro / escuro | App (SharedPreferences) | Persistido localmente |
| Sair (logout) | App + Firebase | Limpa sessão |
| GET /auth/me | Backend | Retorna usuário atual ou 404 |

---

## 2.2 Listas de compras

| Funcionalidade | Onde está | Observação |
|----------------|-----------|------------|
| Criar lista (nome) | App + API POST /shopping-lists | |
| Listar minhas listas | App + API GET /shopping-lists | Com contagem de itens e marcados |
| Abrir detalhe de uma lista | App + API GET /shopping-lists/:id | |
| Adicionar item (por produto existente) | App + API POST .../items | product_id, quantity, price opcional |
| Adicionar item pelo nome (manual) | App | Cria produto com barcode `manual-{uuid}` e adiciona à lista |
| “Não encontrou? Adicione pelo nome” | App (tela Adicionar item) | Quando busca retorna vazio |
| Sugestões “usados recentemente” | App (SharedPreferences) | Últimos nomes de produtos usados |
| Editar quantidade e preço do item | App + API PUT .../items/:id | Diálogo na lista |
| Marcar / desmarcar item (checkbox) | App + API PUT .../items/:id/toggle | |
| Excluir item (swipe) | App + API DELETE .../items/:id | |
| Excluir lista | App + API DELETE /shopping-lists/:id | Com confirmação |
| Total estimado na lista | App | Soma dos (preço × quantidade) dos itens com preço |
| Cache local de listas | App (Hive) | Fallback offline parcial |
| Empty state “lista vazia” | App | Com botão “Adicionar item” |

---

## 2.3 Produtos

| Funcionalidade | Onde está | Observação |
|----------------|-----------|------------|
| Criar produto (nome, barcode, marca, categoria) | API POST /products | Usado ao adicionar manual e pelo scanner |
| Buscar produtos por nome | API GET /products/search?query= | Usado na tela Adicionar item |
| Obter produto por código de barras | API GET /products/barcode/:barcode | Usado no scanner |
| Obter produto por ID | API GET /products/:id | |

---

## 2.4 Preços e supermercados

| Funcionalidade | Onde está | Observação |
|----------------|-----------|------------|
| Registrar preço (produto, supermercado, valor, cidade) | API POST /prices | |
| Histórico de preços por produto | API GET /prices/product/:id/history | Parâmetros: city, days |
| Comparar preços por produto (entre supermercados) | API GET /prices/product/:id/compare | Por cidade |
| Menor preço recente por produto | API GET /prices/product/:id/lowest | |
| Listar supermercados (por cidade) | API GET /supermarkets | |
| Criar supermercado | API POST /supermarkets | |
| Telas no app: Histórico, Comparar | App (rotas /history, /compare, /products/:id/...) | Navegação a partir da home |

---

## 2.5 Scanner

| Funcionalidade | Onde está | Observação |
|----------------|-----------|------------|
| Escanear código de barras | App (mobile_scanner) | |
| Buscar produto por barcode | App + API | Se existir, mostra e permite adicionar a uma lista |
| Escolher lista para adicionar | App | Diálogo com listas do usuário |
| (Se produto não existir) | App | Fluxo para cadastrar produto (nome + barcode) e adicionar existe na API; UX pode ser destacada |

---

## 2.6 Gamificação e perfil

| Funcionalidade | Onde está | Observação |
|----------------|-----------|------------|
| Score do usuário | API GET /scores/me | Pontuação por ações (ex.: registrar preços) |
| Leaderboard | API GET /scores/leaderboard | |
| Adicionar pontos | API POST /scores/add-points | Backend |
| Exibição de score no perfil | App (ProfilePage) | Via _userScoreProvider |
| Tela de perfil | App | Nome, cidade, tema, score, botão sair |

---

## 2.7 Notificações

| Funcionalidade | Onde está | Observação |
|----------------|-----------|------------|
| Registrar token FCM | API POST /notifications/register-token | Backend preparado |
| Enviar notificação (admin) | API POST /notifications/send | Backend |
| Flutter: Firebase Messaging + Local | App | Infraestrutura de notificações |

---

## 2.8 UX e navegação

| Funcionalidade | Onde está | Observação |
|----------------|-----------|------------|
| Onboarding (primeira vez) | App | Tela “Crie listas, escaneie preços…” + Começar; flag em SharedPreferences |
| Bottom navigation | App (ShellRoute + MainScaffold) | Início, Listas, Escanear, Perfil |
| Home | App | Card “Olá, [nome]”, grid: Escanear, Listas, Histórico, Comparar |
| Rotas: login, register, onboarding, home, scanner, profile | App (GoRouter) | |
| Rotas: shopping-lists, create, :id, add-item | App (GoRouter) | Aninhadas no shell |
| Rotas: history, compare, products/:id/history, products/:id/compare | App (GoRouter) | Fora do shell |
| Empty states (lista vazia, erro) | App | Com ícone, texto e ação |
| Loading (spinner) | App | Onde há chamadas async |
| Feedback: SnackBar (sucesso/erro) | App | Lista criada, item adicionado, item atualizado, etc. |
| Tema: cores, tipografia (Inter), botões, inputs | App (AppTheme) | Light e dark |
| Acessibilidade: Semantics, área de toque mín. 48 | App | Em botões e ações principais |

---

## 2.9 Backend e infra

| Componente | Tecnologia |
|------------|------------|
| API | FastAPI, Python |
| Banco | PostgreSQL |
| Auth | Firebase Admin (verificação de token no header) |
| Rotas | auth, products, prices, supermarkets, shopping-lists, scores, notifications |
| CORS | Configurado para o app |

---

# Parte 3 – O que pode ter (roadmap de possibilidades)

## 3.1 Listas

| Funcionalidade | Descrição | Impacto |
|----------------|-----------|----------|
| Compartilhar lista | Link ou convite para outra pessoa ver/editar a mesma lista (família, casa) | Alto – viral e uso em grupo |
| Templates de lista | “Feira”, “Churrasco”, “Mês”, “Festa” com itens sugeridos | Médio – conveniência |
| Lista recorrente | Duplicar lista “toda semana” ou “todo mês” para refazer compras habituais | Médio – hábito |
| Agrupar por categoria | Na lista, agrupar itens por categoria (laticínios, limpeza, etc.) | Médio – organização |
| Ordenar itens | Por nome, categoria, ordem de marcação | Baixo |
| Múltiplas listas ativas | Destacar “lista em uso” ou “lista da semana” | Baixo |

---

## 3.2 Preços e economia

| Funcionalidade | Descrição | Impacto |
|----------------|-----------|----------|
| Alertas de preço | “Avise-me quando este produto estiver abaixo de R$ X” (notificação) | Alto – retenção |
| Preço comunitário | “Último preço registrado na sua região” por produto/cidade | Alto – sensação de dados reais |
| Gráfico de histórico na tela do produto | Gráfico de linha ou barras no app (já existe API) | Médio – decisão informada |
| “Onde comprar esta lista mais barato” | Dado histórico: “Sua lista sai mais barata no Atacadão” | Alto – diferencial |
| Resumo de economia no mês | “Você economizou aproximadamente R$ X este mês” (estimativa) | Alto – valor percebido |
| Filtro por supermercado favorito | Marcar supermercados favoritos e filtrar comparação/histórico | Médio |

---

## 3.3 Produtos e scanner

| Funcionalidade | Descrição | Impacto |
|----------------|-----------|----------|
| Cadastrar produto pelo scanner (UX clara) | Se barcode não existir, tela simples: nome + confirmar e adicionar à lista | Médio |
| Categorias de produtos | Cadastro e filtro por categoria; agrupamento na lista | Médio |
| Foto do produto | Opcional ao cadastrar; exibição na lista ou no histórico | Baixo |
| Scanner mais rápido | Pré-carregar lista de produtos frequentes; feedback imediato | Médio (UX) |

---

## 3.4 Engajamento e gamificação

| Funcionalidade | Descrição | Impacto |
|----------------|-----------|----------|
| Metas | “Economize R$ 50 este mês” com acompanhamento | Alto – gamificação |
| Badges e conquistas | “Primeira lista”, “10 preços escaneados”, “Comparou 5 produtos” | Médio – retenção |
| Níveis ou ranking local | Nível por pontos; ranking por cidade ou entre amigos | Médio |
| Resumo semanal/mensal no perfil | “Você registrou X preços e comparou Y produtos” | Médio |

---

## 3.5 Dados e experiência

| Funcionalidade | Descrição | Impacto |
|----------------|-----------|----------|
| Modo offline | Cache de listas e últimos preços; sync ao voltar online | Alto – uso no mercado |
| Supermercados favoritos | Salvar “meus mercados” e filtrar comparação/histórico | Médio |
| Cidade/região mais presente | Usar cidade em todas as telas de preço (já existe em parte) | Médio |
| Exportar lista (PDF/WhatsApp) | Compartilhar lista em texto ou PDF | Baixo |

---

## 3.6 Marketing e home

| Funcionalidade | Descrição | Impacto |
|----------------|-----------|----------|
| Card “Você economizou R$ X” na home | Quando houver dado de economia (estimativa ou real) | Alto – valor percebido |
| Dica do dia / benefício | Frase rotativa: “Compare antes de comprar”, “Listas evitam impulso” | Médio |
| “Sua próxima lista” | “Lista ‘Mercado’ tem 5 itens – continuar?” com link | Médio – reengajamento |
| CTA principal único | Um botão em destaque: “Criar lista” ou “Escanear preço” | Médio – conversão |

---

# Parte 4 – O que pode ter com IA

Objetivo: usar inteligência artificial para **personalizar**, **antecipar** e **simplificar** decisões, mantendo o foco em listas e preços.

---

## 4.1 Listas e itens

| Ideia com IA | Descrição | Exemplo |
|--------------|-----------|--------|
| Sugestão de itens para a lista | Com base em histórico de listas e frequência (ex.: “você costuma comprar leite toda semana”) | “Adicionar leite e pão? Você costuma comprar toda semana.” |
| Lista por voz | “Adiciona leite, pão e café” → itens criados ou encontrados e adicionados | Comando de voz ou assistente |
| Lista a partir de receita | Usuário informa receita ou número de pessoas → IA sugere lista de ingredientes e quantidades | “Churrasco para 10 pessoas” → lista sugerida |
| Categorização automática | Ao adicionar pelo nome, IA sugere ou define categoria (laticínios, limpeza, etc.) | “Leite desnatado” → categoria “Laticínios” |
| Correção de nome | Sugestão de nome correto ou produto similar quando o nome digitado parece typo ou genérico | “leite integral 1L” → “Leite integral 1L – marca X” |
| Agrupamento inteligente na lista | Ordenar/agrupar por categoria ou por “corredor” (baseado em dados de supermercados) | Itens agrupados como no mercado |

---

## 4.2 Preços e economia

| Ideia com IA | Descrição | Exemplo |
|--------------|-----------|--------|
| Estimativa de total da lista | Com base em preços médios (histórico ou comunitário) por produto/cidade | “Sua lista deve ficar em torno de R$ 180 no Atacadão.” |
| “Onde comprar esta lista mais barato” | Combinar preços por estabelecimento e sugerir o melhor lugar para a lista inteira | “Para esta lista, o melhor preço médio é no Atacadão.” |
| Alertas inteligentes de preço | “O arroz que você compra costuma baixar nesta época” ou “preço 15% abaixo da média” | Notificação: “Arroz X está em promoção perto de você.” |
| Previsão de tendência | “Histórico sugere que o preço pode cair na próxima semana” (série temporal simples) | Texto na tela do produto ou no histórico |
| Sugestão de substituição | “Produto Y está 20% mais barato que X que você costuma comprar” | Na lista ou na comparação |
| Resumo de economia em linguagem natural | “Você economizou cerca de R$ 45 este mês em relação à média dos preços que você costuma ver.” | Card na home ou no perfil |

---

## 4.3 Experiência e descoberta

| Ideia com IA | Descrição | Exemplo |
|--------------|-----------|--------|
| Assistente conversacional | Perguntas como “O que devo comprar para um churrasco para 10 pessoas?” ou “O que está mais barato esta semana?” | Chat ou tela de “Pergunte ao EconomizaBR” |
| Resumo semanal/mensal em texto | “Você gastou R$ X a mais em laticínios que no mês passado” ou “3 produtos que você compra subiram de preço” | Push ou card na home |
| Reconhecimento de produto por foto | Foto da prateleira ou do produto → sugestão de produto e preço (se houver dado) | Alternativa ou complemento ao código de barras |
| Busca semântica | “coisa para passar no pão” → manteiga, margarina, requeijão | Melhora na busca de produtos |
| Recomendações de supermercado | “Com base nos seus produtos e na sua região, estes mercados costumam ter bons preços.” | Na home ou na comparação |

---

## 4.4 Implementação prática (IA)

| Abordagem | Uso sugerido |
|-----------|----------------|
| **Regras + estatísticas** | Alertas (“abaixo da média”), estimativa de total (média por produto), “melhor mercado para a lista” (soma de preços por estabelecimento). Pouco ou nenhum modelo de ML. |
| **Modelos leves (on-device ou API)** | Categorização de produto (texto → categoria), correção de nome, busca semântica (embeddings pequenos). |
| **LLM (API)** | Assistente conversacional, resumos em linguagem natural, “lista a partir de receita”, dicas de economia em texto. Cuidado com custo e latência. |
| **Visão (opcional)** | Reconhecimento de produto por foto: modelo próprio ou API de visão; integrar com catálogo de produtos. |

Prioridade sugerida: primeiro regras e estatísticas (estimativa de total, alertas, “onde comprar a lista mais barato”), depois categorização e textos com IA (resumos, assistente).

---

# Parte 5 – Resumo executivo

## Negócio

- **Proposta de valor:** organizar listas, registrar e comparar preços, decidir com base em histórico.
- **Público:** quem faz compras no supermercado e quer controlar gastos e comparar preços.
- **Problemas:** desorganização, falta de referência de preço, comparação manual, gasto invisível.
- **Frase:** *“Seu analista de preços e listas de compras – organize, compare e economize no supermercado.”*

## O que já tem

- **Auth:** login/cadastro (email + Google), perfil (nome, cidade, tema), registro automático no backend.
- **Listas:** criar, listar, detalhe, adicionar item (busca + manual + “não encontrou?”), editar quantidade/preço, marcar, excluir, total estimado, sugestões recentes, empty states.
- **Produtos:** criar, buscar, por barcode, por ID.
- **Preços:** registrar, histórico por produto, comparar por supermercado, menor preço; supermercados por cidade.
- **Scanner:** código de barras, adicionar a lista, fluxo para produto inexistente.
- **Gamificação:** score, leaderboard (API); score no perfil.
- **Notificações:** FCM + API de token e envio.
- **UX:** onboarding, bottom nav (Início, Listas, Escanear, Perfil), home com ações rápidas, empty states, feedback, tema claro/escuro, acessibilidade básica.

## O que pode ter (sem IA)

- Listas: compartilhar, templates, recorrente, agrupar por categoria.
- Preços: alertas, preço comunitário, gráfico no app, “onde comprar a lista mais barato”, resumo de economia, favoritos.
- Produtos: categorias, UX clara de cadastro pelo scanner.
- Engajamento: metas, badges, ranking, resumo no perfil.
- Dados: offline, supermercados favoritos, exportar lista.
- Home: card de economia, dica do dia, “próxima lista”, CTA único.

## O que pode ter com IA

- Listas: sugestão de itens, lista por voz, lista a partir de receita, categorização automática, correção de nome, agrupamento inteligente.
- Preços: estimativa de total, “onde comprar a lista mais barato”, alertas inteligentes, tendência, substituição mais barata, resumo em linguagem natural.
- Experiência: assistente conversacional, resumo semanal/mensal, reconhecimento por foto, busca semântica, recomendação de supermercado.

Use este documento como base para priorizar backlog, definir MVP de IA e alinhar produto, design e negócio.
