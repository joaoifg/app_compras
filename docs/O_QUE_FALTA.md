# 📋 O Que Falta Fazer - EconomizaBR

**Última atualização:** 13 de Fevereiro de 2026  
**Status do Projeto:** ~85% Completo (MVP funcional, faltam melhorias)

---

## 🎯 RESUMO EXECUTIVO

### ✅ O Que JÁ ESTÁ PRONTO
- ✅ Backend API completa (FastAPI + PostgreSQL)
- ✅ Autenticação Firebase
- ✅ Docker configurado
- ✅ Estrutura Flutter com Clean Architecture
- ✅ Scanner de código de barras básico
- ✅ Telas principais (Login, Home, Perfil)
- ✅ Documentação completa

### ⚠️ O Que FALTA
- ⚠️ Configuração Firebase completa
- ⚠️ Migrations do banco de dados
- ⚠️ Features de UI pendentes
- ⚠️ Testes automatizados
- ⚠️ Deploy em produção
- ⚠️ Publicação nas stores

---

## 🔴 CRÍTICO (Fazer ANTES de Produção)

### 1. Configurar Firebase Completamente
**Status:** ⚠️ Parcialmente configurado

**O que falta:**
- [ ] Criar projeto no Firebase Console
- [ ] Baixar `google-services.json` (Android) → `android/app/`
- [ ] Baixar `GoogleService-Info.plist` (iOS) → `ios/Runner/`
- [ ] Executar `flutterfire configure`
- [ ] Baixar `firebase-admin-sdk.json` → `backend/`
- [ ] Configurar SHA-1 para Google Sign-In

**Impacto:** 🔴 CRÍTICO - Sem isso, autenticação não funciona  
**Esforço:** 30 minutos  
**Guia:** `docs/PASSO_A_PASSO_RAPIDO.md` → Passo 2

---

### 2. Executar Migrations do Banco de Dados
**Status:** ⚠️ Alembic configurado, migrations não executadas

**O que falta:**
```bash
cd backend
docker-compose exec api alembic revision --autogenerate -m "Initial tables"
docker-compose exec api alembic upgrade head
```

**Impacto:** 🔴 CRÍTICO - Sem isso, banco não tem tabelas  
**Esforço:** 5 minutos  
**Guia:** `docs/PROXIMOS_PASSOS.md`

---

### 3. Remover Credenciais Hardcoded
**Status:** ⚠️ Algumas credenciais ainda em código

**O que falta:**
- [ ] Verificar `docker-compose.yml` - usar apenas variáveis de ambiente
- [ ] Verificar `backend/app/config.py` - não hardcodar valores
- [ ] Garantir que `.env` está no `.gitignore`
- [ ] Criar `.env.example` com valores de exemplo (sem senhas)

**Impacto:** 🔴 CRÍTICO - Segurança  
**Esforço:** 15 minutos

---

## 🟡 IMPORTANTE (Fazer para MVP Completo)

### 4. Features de UI Pendentes

#### 4.1 Shopping Lists - UI Completa
**Status:** ⚠️ Backend pronto, UI parcial

**O que falta:**
- [ ] Testar todas as telas de shopping lists
- [ ] Corrigir bugs de UI
- [ ] Adicionar animações
- [ ] Melhorar UX

**Impacto:** 🟡 ALTO - Funcionalidade core  
**Esforço:** 2-3 dias

---

#### 4.2 Histórico de Preços com Gráficos
**Status:** ⚠️ Endpoint existe, UI não implementada

**O que falta:**
- [ ] Criar `PriceHistoryPage`
- [ ] Integrar `fl_chart` (já está nas dependências)
- [ ] Mostrar gráfico de linha
- [ ] Filtros por período
- [ ] Estatísticas (média, menor, maior)

**Impacto:** 🟡 ALTO - Visualização importante  
**Esforço:** 2 dias

---

#### 4.3 Comparação de Preços - UI
**Status:** ⚠️ Endpoint existe, UI não implementada

**O que falta:**
- [ ] Criar `PriceComparisonPage`
- [ ] Listar produtos com preços por supermercado
- [ ] Destacar menor preço
- [ ] Filtros e ordenação

**Impacto:** 🟡 ALTO - Funcionalidade core  
**Esforço:** 2-3 dias

---

#### 4.4 Integração Completa do Scanner
**Status:** ⚠️ Scanner funciona, não integra com API

**O que falta:**
- [ ] Após escanear, buscar produto na API
- [ ] Se não existir, permitir criar produto
- [ ] Mostrar informações do produto
- [ ] Permitir submeter preço diretamente
- [ ] Seleção de supermercado no fluxo

**Impacto:** 🟡 ALTO - Melhora UX  
**Esforço:** 1-2 dias

---

### 5. Testes Automatizados
**Status:** ❌ Não implementado

**O que falta:**

#### Backend
- [ ] Testes unitários (pytest)
- [ ] Testes de integração
- [ ] Testes de API (FastAPI TestClient)
- [ ] Coverage mínimo de 70%

#### Flutter
- [ ] Testes unitários
- [ ] Testes de widget
- [ ] Testes de integração

**Impacto:** 🟡 ALTO - Qualidade e confiabilidade  
**Esforço:** 5-7 dias

---

### 6. Deploy em Produção

#### 6.1 Backend
**Status:** ❌ Apenas local

**O que falta:**
- [ ] Escolher plataforma (Railway, Render, AWS, etc)
- [ ] Configurar variáveis de ambiente
- [ ] PostgreSQL em produção
- [ ] SSL/HTTPS
- [ ] Monitoring (Sentry, etc)
- [ ] Logs centralizados

**Impacto:** 🟡 CRÍTICO - Necessário para produção  
**Esforço:** 2-3 dias  
**Guia:** `docs/DEVOPS_INFRA_ANALISE.md`

---

#### 6.2 App (Google Play / App Store)
**Status:** ❌ Apenas desenvolvimento

**O que falta:**

**Android:**
- [ ] Criar keystore
- [ ] Configurar assinatura de release
- [ ] Build do AAB
- [ ] Screenshots e descrição
- [ ] Política de privacidade
- [ ] Submeter para review

**iOS:**
- [ ] Configurar certificados Apple
- [ ] Provisioning profiles
- [ ] Build do IPA
- [ ] Screenshots e descrição
- [ ] Política de privacidade
- [ ] Submeter para review

**Impacto:** 🟡 CRÍTICO - Necessário para distribuição  
**Esforço:** 3-5 dias  
**Guia:** `docs/GUIA_PUBLICACAO_STORES.md`

---

## 🟢 DESEJÁVEL (Melhorias Futuras)

### 7. Melhorias de UX/UI

- [ ] Dark mode
- [ ] Animações e transições
- [ ] Busca avançada (filtros múltiplos)
- [ ] Perfil completo (estatísticas, badges)
- [ ] Melhorias de performance

**Impacto:** 🟢 MÉDIO - Melhora experiência  
**Esforço:** 3-5 dias

---

### 8. Features Extras

- [ ] Google Sign-In / Apple Sign-In
- [ ] Recuperação de senha
- [ ] Notificações push
- [ ] Mapa de supermercados
- [ ] Compartilhamento social
- [ ] Sistema de gamificação

**Impacto:** 🟢 MÉDIO-BAIXO - Engajamento  
**Esforço:** 5-10 dias

---

### 9. DevOps e Infraestrutura

- [ ] CI/CD Pipeline (GitHub Actions)
- [ ] Testes automáticos no PR
- [ ] Linting automático
- [ ] Backup automático do banco
- [ ] Monitoring avançado (Prometheus, Grafana)
- [ ] Logging estruturado

**Impacto:** 🟢 MÉDIO - Produtividade e confiabilidade  
**Esforço:** 3-5 dias  
**Guia:** `docs/DEVOPS_INFRA_ANALISE.md`

---

## 📊 CHECKLIST COMPLETO

### 🔴 Antes de Produção (CRÍTICO)
- [ ] Configurar Firebase completamente
- [ ] Executar migrations do banco
- [ ] Remover credenciais hardcoded
- [ ] Testar todas as funcionalidades principais
- [ ] Deploy do backend em produção
- [ ] Configurar SSL/HTTPS
- [ ] Política de privacidade publicada

### 🟡 MVP Completo
- [ ] Shopping Lists UI completa e testada
- [ ] Histórico de preços com gráficos
- [ ] Comparação de preços UI
- [ ] Scanner integrado com API
- [ ] Testes básicos implementados
- [ ] App publicado nas stores

### 🟢 Melhorias Futuras
- [ ] Dark mode
- [ ] Animações
- [ ] Autenticação social
- [ ] Notificações push
- [ ] CI/CD completo
- [ ] Monitoring avançado

---

## 🎯 PRIORIZAÇÃO RECOMENDADA

### Semana 1 (CRÍTICO)
1. ✅ Configurar Firebase
2. ✅ Executar migrations
3. ✅ Remover credenciais hardcoded
4. ✅ Testar funcionalidades básicas

### Semana 2-3 (MVP)
5. ✅ Shopping Lists UI completa
6. ✅ Histórico de preços
7. ✅ Comparação de preços
8. ✅ Scanner integrado

### Semana 4 (Produção)
9. ✅ Deploy backend
10. ✅ Publicar nas stores
11. ✅ Testes básicos

### Semana 5+ (Melhorias)
12. ✅ Dark mode
13. ✅ Animações
14. ✅ Features extras

---

## 📚 DOCUMENTAÇÃO RELACIONADA

- **O Que Já Foi Feito:** `docs/FUNCIONALIDADES_IMPLEMENTADAS.md`
- **Sugestões de Melhorias:** `docs/SUGESTOES_MELHORIAS.md`
- **Passo a Passo Rápido:** `docs/PASSO_A_PASSO_RAPIDO.md`
- **Guia Publicação:** `docs/GUIA_PUBLICACAO_STORES.md`
- **DevOps/Infra:** `docs/DEVOPS_INFRA_ANALISE.md`

---

## 💡 NOTAS IMPORTANTES

1. **Firebase é OBRIGATÓRIO** - Sem ele, autenticação não funciona
2. **Migrations são OBRIGATÓRIAS** - Sem elas, banco não tem tabelas
3. **Deploy pode ser feito gradualmente** - Backend primeiro, depois app
4. **Testes podem ser adicionados depois** - Mas são importantes para qualidade
5. **Features extras são opcionais** - Foque no MVP primeiro

---

**Última atualização:** 13 de Fevereiro de 2026  
**Próxima revisão:** Após completar itens críticos
