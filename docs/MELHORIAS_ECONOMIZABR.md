# EconomizaBR – Pontos de melhoria para um app inovador

Este documento lista melhorias de **funcionalidade**, **UX** e **diferenciação** para tornar o EconomizaBR mais completo e competitivo.

---

## 1. Funcionalidade crítica: adicionar itens à lista

### Problema atual
- Na tela **Adicionar Item** o usuário só consegue incluir itens **buscando produtos já cadastrados** no backend.
- Como não há produtos pré-cadastrados, a busca sempre retorna vazio e **não há como adicionar nada** à lista.

### Melhorias necessárias

| Prioridade | Melhoria | Descrição |
|------------|----------|-----------|
| **Alta** | **Cadastrar item manualmente** | Permitir digitar o **nome do item** (e opcionalmente quantidade) e adicionar à lista **sem depender de busca**. No backend: criar produto com barcode opcional ou ficto (ex.: `manual-{uuid}`) e então adicionar à lista. |
| **Alta** | **“Não encontrou? Cadastre o produto”** | Quando a busca não retornar resultados, mostrar opção: *“Não encontrou? Adicione pelo nome”* ou *“Cadastrar produto”*, levando ao fluxo de criar produto (nome + barcode opcional) e em seguida adicionar à lista. |
| **Média** | **Itens “livres” na lista** | Alternativa: modelo de **item de lista** com apenas nome + quantidade (sem `product_id`). Exige mudança no backend (ex.: `ShoppingListItemCreate` com `product_id` opcional + `name` opcional). |
| **Média** | **Sugestões e histórico** | Ao buscar, sugerir itens que o usuário já usou em outras listas (histórico por usuário). |

**Resumo:** o app precisa de pelo menos um caminho claro para **adicionar itens quando não existem produtos no sistema** (item manual ou cadastro de produto a partir da própria lista).

---

## 2. Experiência do usuário (UX)

### 2.1 Primeira impressão e onboarding
- **Home** hoje é só um grid com 4 ações; falta contexto e valor percebido.
- **Sugestões:**  
  - Pequeno onboarding na primeira abertura: “Crie listas, escaneie preços, compare e economize.”  
  - Card de boas-vindas com uma ação principal (ex.: “Criar minha primeira lista”).  
  - Dicas contextuais (tooltips) nas primeiras vezes em “Escanear”, “Listas”, “Adicionar item”.

### 2.2 Listas de compras
- **Lista vazia:** mensagem “Toque no + para adicionar itens” está ok; garantir que **adicionar item** funcione mesmo sem produtos no banco (item manual).
- **Adicionar item:**  
  - Deixar explícito que pode **digitar um nome** e adicionar mesmo sem resultado na busca.  
  - Botão fixo “Adicionar pelo nome” ou “Item que não está na lista”.  
  - Feedback imediato: “Item adicionado” e voltar para a lista com o novo item visível.
- **Detalhe da lista:**  
  - Ordenação (por nome, por categoria, por “marcados por último”).  
  - Agrupar por categoria, se o produto tiver categoria.  
  - Editar quantidade e preço direto no item (tap longo ou ícone de lápis).  
  - Total estimado sempre visível (já existe; manter e destacar).

### 2.3 Navegação e clareza
- **Bottom navigation** em vez de só botões na home: “Início”, “Listas”, “Escanear”, “Perfil” (ou similar) para acesso rápido às funções principais.
- **Breadcrumb / título:** em “Adicionar Item”, deixar claro o nome da lista (ex.: “Mercado – Adicionar item”).
- **Voltar:** comportamento consistente (seta e/ou gesto) em todas as telas.

### 2.4 Feedback e estados
- **Loading:** skeleton ou placeholder nas listas e no detalhe em vez de só `CircularProgressIndicator` centralizado.
- **Erro:** mensagem amigável + “Tentar novamente” (já existe em parte; padronizar).
- **Sucesso:** SnackBar curto para “Item adicionado”, “Lista criada”, “Preço registrado”.
- **Empty states:** ícone + texto + uma ação (ex.: “Nenhum produto encontrado. Adicione pelo nome.”).

### 2.5 Acessibilidade e usabilidade
- Tamanhos de toque adequados (mín. ~48dp).
- Contraste de cores (texto em cinza claro sobre fundo branco, etc.).
- Suporte a leitura de tela (semântica dos botões e listas).
- Teclado: tipo numérico onde for quantidade/preço; “Concluído” para fechar teclado.

---

## 3. Visual e identidade
- **Tema:** definir paleta fixa (primária, secundária, superfícies, erro) e usar de forma consistente (já existe `AppTheme`; revisar uso).
- **Ícones e ilustrações:** ícones mais alinhados ao domínio (compras, preço, economia); ilustrações em telas vazias e onboarding.
- **Tipografia:** hierarquia clara (título da tela, subtítulo, corpo, legenda).
- **Cards e listas:** bordas, sombra e espaçamento uniformes para parecer um produto “polido”.

---

## 4. Funcionalidades que diferenciam (inovação)

### 4.1 Preços e economia
- **Histórico de preços por produto:** já existe rota; destacar na UI (gráfico simples no app e link “Ver histórico” no item).
- **Comparação de preços entre supermercados:** já existe fluxo; melhorar descoberta (ex.: “Comparar preços” a partir do item na lista).
- **Alertas de preço:** “Avise-me quando este produto estiver abaixo de R$ X” (ex.: notificação quando alguém registrar preço menor).
- **Preço comunitário:** mostrar “Último preço registrado na sua região” (por cidade ou CEP) para dar sensação de dados reais e úteis.

### 4.2 Listas
- **Compartilhar lista:** link ou convite para outra pessoa ver/editar a mesma lista (família, casa compartilhada).
- **Templates de lista:** “Lista de feira”, “Lista do mês”, “Churrasco” com itens sugeridos.
- **Lista recorrente:** duplicar lista “toda semana” ou “todo mês” para refazer compras habituais.

### 4.3 Scanner e produtos
- **Scanner de código de barras:** já existe; fluxo pós-scan: se produto não existir, **cadastrar na hora** (nome + barcode) e adicionar à lista.
- **Foto do produto:** opcional ao cadastrar produto, para reconhecimento futuro ou só identificação visual.
- **Categorias:** filtros e agrupamento por categoria (laticínios, limpeza, etc.) na lista e na busca.

### 4.4 Engajamento e gamificação
- **Score do usuário:** já existe no backend; exibir no perfil de forma clara (ex.: “Você registrou X preços e economizou Y reais”).
- **Metas:** “Economize R$ 50 este mês” com base em preços registrados e comparados.
- **Badges:** “Primeira lista”, “10 preços escaneados”, “Comparou 5 produtos”.

### 4.5 Dados e localização
- **Cidade/região:** usar a cidade do usuário para “preços perto de você” e rankings locais.
- **Supermercados favoritos:** filtrar comparação e histórico por supermercados que o usuário mais usa.
- **Offline:** cache de listas e últimos preços vistos para uso sem internet (sync quando voltar).

---

## 5. Resumo de prioridades

| Fase | Foco | Itens |
|------|------|--------|
| **1 – Essencial** | Usar listas de verdade | Item manual / “adicionar pelo nome”; fluxo “não encontrou → cadastrar”; empty state útil na busca |
| **2 – UX** | Clareza e confiança | Bottom nav; feedback (loading/erro/sucesso); editar item na lista; melhor empty states |
| **3 – Diferenciação** | Valor e retenção | Alertas de preço; compartilhar lista; scanner criando produto; score e metas no perfil |
| **4 – Escala** | Produto “redondo” | Offline; templates; categorias; preço comunitário por região |

---

## 6. Conclusão

O principal bloqueio hoje é **não conseguir adicionar itens à lista** quando não há produtos cadastrados. Resolver isso com **“adicionar item pelo nome”** (e/ou cadastro de produto quando a busca está vazia) é o primeiro passo para o app ser utilizável no dia a dia.

Em seguida, melhorar a **UX** (navegação, feedback, empty states) e depois ativar **funcionalidades que diferenciam** (preço comunitário, compartilhar lista, alertas, gamificação) farão do EconomizaBR um app não só funcional, mas inovador no espaço de listas de compras e economia.
