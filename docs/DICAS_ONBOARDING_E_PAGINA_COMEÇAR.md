# Dicas: Página de Entrada e Onboarding Mais Chamativos

> Explicar o app de forma sucinta, sem exigir login na hora, e tornar a página "Começar" mais atraente.

---

## 1. Fluxo Recomendado (Sem Login Imediato)

### Situação atual
- Usuário entra direto na tela de **Login**
- Quem não tem conta não vê nada do app

### Fluxo ideal
1. **Landing / Começar** → Mostra o que o app faz, com imagens e benefícios
2. **Opções:** "Criar conta" | "Entrar" | **"Explorar sem conta"** (opcional)
3. Só pede login quando for necessário (criar lista, registrar preço, etc.)

---

## 2. Elementos para a Página "Começar" Ficar Chamativa

### 2.1 Hero visual
- **Ilustração ou mockup** do app (celular mostrando lista de compras + comparação de preços)
- **Ícones animados** (listas, scanner, gráfico de economia)
- **Gradiente ou cores fortes** para destaque da marca

### 2.2 Proposta de valor em 3 bullets
- 📋 **Liste** — Crie listas e organize suas compras
- 🔍 **Compare** — Veja onde está mais barato
- 💰 **Economize** — Receba alertas e tome decisões inteligentes

### 2.3 Social proof (se tiver)
- "Mais de X usuários economizando"
- "R$ Y economizados este mês pela comunidade"
- Avaliação na loja (estrelas)

### 2.4 Screenshots em carrossel
- 3–4 imagens do app em uso (listas, scanner, promoções perto de você)
- Swipe horizontal para mostrar as telas
- Legenda curta em cada uma

### 2.5 CTA (Call to Action)
- Botão principal: **"Começar grátis"** ou **"Ver promoções perto de mim"**
- Botão secundário: **"Já tenho conta"**
- Evitar só "Começar" — usar texto que explique o benefício

---

## 3. Branding e Identidade

### Nome e slogan
- **EconomizaBR** — já é claro e memorável
- Slogan curto: *"Seu analista de preços do supermercado"* ou *"Liste, compare e economize"*

### Cores
- Verde (economia, crescimento) — alinhado com a proposta
- Contraste forte para leitura fácil

### Logo
- Ícone único (carrinho + gráfico, ou cifrão com check)
- Versão para fundo claro e escuro

---

## 4. Formas de Explicar o App de Forma Sucinta

| Formato | Exemplo | Impacto |
|---------|---------|---------|
| **Uma frase** | "Organize suas compras e descubra onde está mais barato" | Rápido |
| **3 ícones + textos** | Lista → Comparar → Economizar | Visual |
| **Video curto (5–10 s)** | Animação do fluxo: lista → scan → preço | Alto |
| **GIF ou Lottie** | App em uso (scroll, tap) | Engajamento |
| **Infográfico** | "Antes: R$ 150 | Depois: R$ 120" | Tangível |
| **Mockup do celular** | Tela do app dentro de um frame de iPhone | Familiar |

---

## 5. Sugestão de Layout da Página "Começar"

```
┌─────────────────────────────────────┐
│                                     │
│     [Logo EconomizaBR]              │
│     "Liste, compare e economize"    │
│                                     │
│  ┌─────────────────────────────┐   │
│  │  [Screenshot ou ilustração]  │   │
│  │  (mockup do app em uso)      │   │
│  └─────────────────────────────┘   │
│                                     │
│  ✓ Crie listas em segundos          │
│  ✓ Compare preços entre mercados    │
│  ✓ Promoções perto de você          │
│                                     │
│  ┌─────────────────────────────┐   │
│  │   Começar grátis             │   │  ← Botão principal
│  └─────────────────────────────┘   │
│                                     │
│  Já tem conta? Entrar               │
│                                     │
└─────────────────────────────────────┘
```

---

## 6. "Explorar sem Conta" (Opcional)

- Permitir **ver promoções perto de mim** (por cidade) sem login
- Mostrar **lista de mercados** da região
- Ao tentar **criar lista** ou **registrar preço** → pedir login
- Aumenta conversão: o usuário já viu valor antes de cadastrar

---

## 7. Ordem das Telas (Fluxo Atual vs. Sugerido)

### Atual
1. Login (ou Register)
2. Onboarding (se nunca viu)
3. Home

### Sugerido
1. **Landing / Começar** (nova tela chamativa)
   - Explica o app
   - Botões: "Começar grátis" | "Entrar"
2. "Começar grátis" → Register
3. "Entrar" → Login
4. Após login → Onboarding (só na primeira vez) → Home

---

## 8. Implementação Técnica (Resumo)

| Item | Onde | Esforço |
|------|------|---------|
| Nova página Landing | Antes do login | Médio |
| Carrossel de screenshots | Landing | Baixo |
| Botão "Explorar sem conta" | Landing + rota pública | Médio |
| Ajuste de rota inicial | `initialLocation: '/'` | Baixo |
| Ilustrações/mockups | Assets ou pacote (undraw, etc.) | Baixo |

---

## 9. Recursos de Design (Grátis)

- **Undraw** — Ilustrações vetoriais
- **Freepik** — Mockups de celular
- **LottieFiles** — Animações JSON
- **Google Fonts** — Tipografia (Plus Jakarta Sans, Inter)

---

## 10. Checklist Rápido

- [ ] Trocar tela inicial de Login para Landing/Começar
- [ ] Adicionar 3–4 benefícios visuais (ícones + texto)
- [ ] Usar screenshot ou mockup do app
- [ ] CTA claro: "Começar grátis" em vez de só "Começar"
- [ ] Link "Já tenho conta" para Login
- [ ] (Opcional) "Explorar" sem login para ver promoções
- [ ] Slogan forte e consistente em todo o fluxo

---

**Última atualização:** Fevereiro 2026
