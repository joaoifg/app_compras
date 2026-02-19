# EconomizaBR – Brief de negócio, funcionalidades e referência para novo visual

Documento de referência para reposicionamento visual e para basear o redesign da tela inicial e da identidade do app.

---

## 1. O que o app faz (negócio)

### Proposta de valor
O **EconomizaBR** é um app de **economia no supermercado** que ajuda o usuário a:
- **Organizar** o que precisa comprar (listas)
- **Registrar e comparar preços** (por produto e por estabelecimento)
- **Tomar decisão** com base em histórico e comparação

### Público-alvo
- Consumidores que fazem compras em supermercado (semanal/mensal)
- Quem quer controlar gastos e evitar compras por impulso
- Famílias ou pessoas que planejam listas antes de ir ao mercado
- Usuários que se importam com preço e querem saber “onde está mais barato”

### Problema que resolve
- **Desorganização:** “esqueci de anotar o que precisava”
- **Falta de referência de preço:** “não sei se está caro ou barato”
- **Comparação manual:** “preciso anotar em vários lugares para comparar”
- **Gasto invisível:** “gasto sem saber quanto foi por categoria ou por mês”

### Posicionamento em uma frase
*“Seu analista de preços e listas de compras – organize, compare e economize no supermercado.”*

---

## 2. Funcionalidades

### 2.1 O que já existe

| Área | Funcionalidade | Descrição breve |
|------|----------------|-----------------|
| **Auth** | Login / cadastro | Email/senha e Google Sign-In (Firebase) |
| **Auth** | Perfil | Nome, cidade, tema claro/escuro, score, sair |
| **Listas** | Criar listas | Nome da lista (ex.: “Mercado”, “Feira”) |
| **Listas** | Ver listas | Lista de listas com contagem de itens marcados |
| **Listas** | Detalhe da lista | Itens com checkbox, quantidade, preço, total estimado |
| **Listas** | Adicionar item | Busca por produto **ou** adicionar pelo nome (manual) |
| **Listas** | Editar item | Alterar quantidade e preço no item |
| **Listas** | Marcar/desmarcar | Checkbox por item |
| **Listas** | Excluir item/lista | Swipe para excluir item; botão excluir lista |
| **Listas** | Histórico local | Sugestões “usados recentemente” ao adicionar item |
| **Scanner** | Código de barras | Escanear produto e adicionar a uma lista |
| **Preços** | Histórico por produto | Rota/API para histórico de preços por produto |
| **Preços** | Comparar preços | Comparação entre supermercados por produto |
| **Gamificação** | Score | Backend de pontuação (registrar preços, etc.) |
| **UX** | Onboarding | Tela de boas-vindas na primeira vez |
| **UX** | Bottom nav | Início, Listas, Escanear, Perfil |
| **UX** | Empty states | Lista vazia, erro, loading com ações claras |

### 2.2 O que pode ter (para ser o melhor do mercado)

| Categoria | Funcionalidade | Impacto |
|-----------|----------------|--------|
| **Preços** | Alertas de preço (“Avise quando estiver abaixo de R$ X”) | Alto – retenção e uso recorrente |
| **Preços** | Preço comunitário (“Último preço na sua região”) | Alto – sensação de dados reais |
| **Preços** | Gráfico de histórico na tela do produto | Médio – decisão informada |
| **Listas** | Compartilhar lista (família / casa) | Alto – viral e uso em grupo |
| **Listas** | Templates (“Feira”, “Churrasco”, “Mês”) | Médio – conveniência |
| **Listas** | Lista recorrente (semanal/mensal) | Médio – hábito |
| **Listas** | Agrupar por categoria na lista | Médio – organização |
| **Produtos** | Categorias (filtro, agrupamento) | Médio – navegação |
| **Produtos** | Cadastrar produto pelo scanner (nome + código) | Já próximo; destacar na UX |
| **Engajamento** | Metas (“Economize R$ X este mês”) | Alto – gamificação |
| **Engajamento** | Badges e conquistas | Médio – diversão e retenção |
| **Dados** | Supermercados favoritos / filtro por região | Médio – relevância |
| **Dados** | Modo offline (listas + cache de preços) | Alto – uso no mercado |
| **Marketing** | Destaque de economia na home (“Você economizou R$ X”) | Alto – valor percebido |

---

## 3. Tela inicial – parte de marketing (o que pode ter)

Objetivo: a **primeira tela** (home) deve comunicar valor e direcionar para as ações principais, além de eventualmente mostrar resultado (economia, progresso).

### 3.1 Blocos sugeridos para a home

| Bloco | Conteúdo | Objetivo |
|-------|----------|----------|
| **Hero / boas-vindas** | “Olá, [Nome]” + frase curta: “Organize suas compras e compare preços para economizar.” | Conexão pessoal + proposta em uma linha |
| **Card de economia (se tiver dado)** | “Este mês você economizou aproximadamente R$ X” ou “X preços registrados na sua região” | Prova de valor; incentiva uso |
| **Ação principal** | Um CTA em destaque: “Criar lista” ou “Escanear preço” | Reduz fricção para o primeiro uso |
| **Ações rápidas (grid)** | Ícones + rótulos: Listas, Escanear, Histórico, Comparar (como hoje, mas com rótulos de valor: “Minhas listas”, “Escanear preço”, etc.) | Acesso rápido às funções principais |
| **Dica do dia / benefício** | Frase rotativa: “Compare preços antes de comprar” / “Listas evitam compras por impulso” | Educa e reforça benefício |
| **Próxima lista (se existir)** | “Sua lista ‘Mercado’ tem 5 itens – continuar?” com link para a lista | Reengajamento e contexto |
| **Score / gamificação (opcional)** | “Você está no nível X” ou “X pontos – falta Y para o próximo badge” | Engajamento e sensação de progresso |

### 3.2 Hierarquia visual desejada
1. **Mais em evidência:** saudação + proposta em uma linha (hero).
2. **Em destaque:** card de economia (quando houver dado) ou CTA principal.
3. **Segundo nível:** grid de ações rápidas (ícones grandes, rótulos claros).
4. **Terciário:** dica, próxima lista, score (texto menor, menos peso visual).

### 3.3 Tom de voz para textos de marketing
- **Objetivo:** confiança, simplicidade, benefício claro.
- **Exemplos:** “Economize no dia a dia”, “Compare antes de comprar”, “Suas listas, seus preços, sua economia”.

---

## 4. Paletas – o que pode ser melhorado

### 4.1 Paleta atual (referência)

| Uso | Cor atual | Hex | Observação |
|-----|-----------|-----|------------|
| Primária | Verde | `#2E7D32` | Verde forte; transmite “natureza / economia” |
| Secundária | Verde claro | `#66BB6A` | Harmônico com a primária |
| Accent | Laranja | `#FF6F00` | Contraste quente; pode competir com o verde |
| Erro | Vermelho | `#D32F2F` | Adequado para erro |
| Fundo | Cinza claro | `#F5F5F5` | Neutro |
| Superfície | Branco | `#FFFFFF` | Neutro |
| Texto principal | Quase preto | `#212121` | Bom contraste |
| Texto secundário | Cinza | `#757575` | Pode ficar fraco em fundos claros |

### 4.2 Pontos fracos da paleta atual
- **Verde + laranja:** podem parecer “genéricos” (muitos apps de finanças/saúde usam verde; laranja é comum em CTAs). Dificulta diferenciação.
- **Pouca hierarquia de cor:** primária domina; accent aparece pouco e de forma dispersa; falta uma cor “de sucesso” ou “de economia” consistente.
- **Texto secundário (#757575):** em fundo `#F5F5F5` o contraste pode ficar abaixo do ideal para acessibilidade (WCAG AA).
- **Falta de “cor de destaque positivo”:** não há uma cor clara para “economia”, “sucesso” ou “melhor preço” (ex.: verde mais claro, ou um tom único).
- **Dark mode:** usa o mesmo verde; pode ganhar com um verde mais claro/brilhante para elementos interativos e um fundo realmente escuro para contraste.

### 4.3 Sugestões para o novo visual

**Opção A – Manter verde, refinando**
- **Primária:** manter verde, mas testar um tom mais “moderno” (ex.: `#1B5E20` mais escuro ou `#388E3C` mais vibrante).
- **Secundária:** verde mais claro para fundos e estados hover (`#C8E6C9` ou similar).
- **Accent:** trocar laranja por um **âmbar/dourado** (`#FFA000` ou `#FFC107`) para “economia / valor”, ou por um **azul** para “confiança / informação”.
- **Sucesso / economia:** definir um verde específico para “economizou” / “melhor preço” (ex.: `#2E7D32` ou um verde mais saturado).
- **Texto secundário:** escurecer para `#616161` ou `#6D6D6D` em fundo claro para melhor contraste.

**Opção B – Nova identidade (exemplo: azul + âmbar)**
- **Primária:** azul (`#1565C0` ou `#0D47A1`) – confiança, tecnologia, clareza.
- **Secundária:** azul claro para fundos.
- **Accent:** âmbar/dourado para CTAs e “economia” (`#FF8F00`).
- **Sucesso / economia:** verde (`#2E7D32`) só para “economizou”, “melhor preço”, badges positivos.

**Opção C – Minimalista / neutro**
- **Primária:** cinza escuro ou índigo suave (`#3949AB`).
- **Accent:** uma única cor de ação (ex.: verde ou laranja) só para botões e links importantes.
- **Fundos:** branco e cinza muito suave; pouco uso de cor em superfícies.

### 4.4 Checklist para a nova paleta
- [ ] Contraste de texto (mín. 4,5:1 para texto normal, 3:1 para grande).
- [ ] Primária e accent distintas e usadas de forma consistente (primária = identidade; accent = ação/destaque).
- [ ] Cor dedicada para “sucesso / economia” (mensagens positivas e cards de economia).
- [ ] Dark mode com fundo escuro de verdade (`#121212` ou similar) e primária/accent ajustados para contraste.
- [ ] Acessibilidade: evitar só “verde vs vermelho” para status; usar ícone + texto quando possível.

---

## 5. Resumo para o novo visual

- **Negócio:** app de listas de compras + comparação e histórico de preços para economizar no supermercado.
- **Funcionalidades:** listas (criar, itens manuais, editar, marcar), scanner, histórico e comparação de preços, score; possíveis evoluções: alertas, preço comunitário, compartilhar lista, metas, offline.
- **Tela inicial:** hero (olá + proposta), card de economia (se houver), CTA principal, grid de ações rápidas, dica/benefício, opcionalmente próxima lista e score.
- **Paletas:** melhorar contraste do texto secundário; definir bem primária vs accent; acrescentar cor de “economia/sucesso”; considerar nova identidade (ex.: azul + âmbar) ou refinamento do verde; garantir dark mode legível e acessível.

Use este documento como base para o novo visual (telas, componentes e tema do app).
