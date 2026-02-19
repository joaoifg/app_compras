# 🚀 Passo a Passo Rápido - Como Rodar o EconomizaBR

## ✅ Checklist Rápido

- [ ] Flutter instalado
- [ ] Docker instalado
- [ ] Conta Firebase criada
- [ ] Backend rodando
- [ ] App rodando no celular/emulador

---

## 📋 PRÉ-REQUISITOS

### 1. Instalar Ferramentas

```bash
# Verificar se Flutter está instalado
flutter --version

# Verificar se Docker está instalado
docker --version
docker-compose --version

# Se não tiver, instale:
# Flutter: https://flutter.dev/docs/get-started/install
# Docker: https://docker.com/get-started
```

### 2. Conta Firebase

- Acesse: https://console.firebase.google.com
- Crie uma conta (grátis)

---

## 🎯 PASSO A PASSO COMPLETO

### PASSO 1: Clonar e Entrar no Projeto

```bash
# Se ainda não clonou:
git clone <url-do-repositorio>
cd app_compras
```

---

### PASSO 2: Configurar Firebase (5 minutos)

#### 2.1 Criar Projeto no Firebase

1. Acesse: https://console.firebase.google.com
2. Clique em **"Adicionar projeto"**
3. Nome: `EconomizaBR`
4. Clique em **"Criar projeto"**

#### 2.2 Ativar Authentication

1. No Firebase Console → **Authentication** → **Sign-in method**
2. Ative: **Email/Senha** ✅
3. (Opcional) Ative: **Google** ✅

#### 2.3 Registrar App Android

1. Firebase Console → Ícone **Android** 📱
2. Package name: `com.economizabr.economizabr`
3. Baixe o arquivo `google-services.json`
4. Coloque em: `android/app/google-services.json`

#### 2.4 Configurar FlutterFire

```bash
# Instalar FlutterFire CLI
dart pub global activate flutterfire_cli

# Configurar (selecione seu projeto Firebase)
flutterfire configure
```

#### 2.5 Baixar Credencial Admin SDK (Backend)

1. Firebase Console → **Configurações do Projeto** → **Contas de serviço**
2. Clique em **"Gerar nova chave privada"**
3. Salve como: `backend/firebase-admin-sdk.json`

---

### PASSO 3: Subir o Backend (2 minutos)

#### Opção A: Com Docker (RECOMENDADO) 🐳

```bash
cd backend

# 1. Copiar arquivo de configuração
cp env.example .env

# 2. Editar .env (opcional - os defaults funcionam para dev)
# Windows: notepad .env
# Linux/Mac: nano .env

# 3. Subir tudo (PostgreSQL + API)
docker-compose up -d

# 4. Verificar se está rodando
docker-compose ps

# 5. Ver logs (opcional)
docker-compose logs -f api
```

✅ **Backend rodando em:** http://localhost:8000  
✅ **Documentação API:** http://localhost:8000/docs

#### Opção B: Sem Docker (Manual)

```bash
cd backend

# 1. Criar ambiente virtual
python -m venv venv

# 2. Ativar venv
# Windows:
venv\Scripts\activate
# Linux/Mac:
source venv/bin/activate

# 3. Instalar dependências
pip install -r requirements.txt

# 4. Configurar .env
cp env.example .env

# 5. Instalar PostgreSQL localmente OU usar Docker só para o banco:
docker-compose up -d postgres

# 6. Rodar API
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

---

### PASSO 4: Configurar o App Flutter (1 minuto)

```bash
# Voltar para raiz do projeto
cd ..

# 1. Instalar dependências
flutter pub get

# 2. Gerar código (Freezed, Retrofit, etc)
dart run build_runner build --delete-conflicting-outputs
```

---

### PASSO 5: Rodar no Celular/Emulador

#### Opção A: Emulador Android 📱

```bash
# 1. Listar emuladores disponíveis
flutter emulators

# 2. Iniciar emulador
flutter emulators --launch <nome_do_emulador>

# OU abra Android Studio → Device Manager → Inicie um AVD

# 3. Rodar o app
flutter run
```

#### Opção B: Celular Físico Android 📱

1. **Ativar Modo Desenvolvedor:**
   - Configurações → Sobre o telefone → Toque 7x em "Número da versão"

2. **Ativar Depuração USB:**
   - Configurações → Opções de desenvolvedor → Depuração USB ✅

3. **Conectar via USB:**
   ```bash
   # Verificar se detectou
   flutter devices
   
   # Rodar
   flutter run
   ```

4. **⚠️ IMPORTANTE:** Se usar celular físico, altere a URL da API:
   - Edite: `lib/core/constants/app_constants.dart`
   - Mude de `http://10.0.2.2:8000` para `http://SEU_IP:8000`
   - Descubra seu IP: `ipconfig` (Windows) ou `ifconfig` (Linux/Mac)

#### Opção C: Simulador iOS (apenas macOS) 🍎

```bash
# Abrir simulador
open -a Simulator

# Rodar app
flutter run
```

---

## ✅ VERIFICAR SE ESTÁ FUNCIONANDO

### 1. Backend está rodando?

```bash
# Teste no navegador ou terminal:
curl http://localhost:8000/health

# Deve retornar: {"status":"healthy"}

# OU abra no navegador:
# http://localhost:8000/docs
```

### 2. App está conectando?

- Abra o app no celular/emulador
- Tente fazer login ou cadastro
- Se funcionar, está tudo OK! ✅

---

## 🐛 PROBLEMAS COMUNS

### ❌ "Connection refused" no app

**Solução:**
- Verifique se backend está rodando: `docker-compose ps`
- No emulador Android, use: `http://10.0.2.2:8000`
- No celular físico, use o IP da sua máquina na rede

### ❌ "Firebase not initialized"

**Solução:**
```bash
# Reconfigurar Firebase
flutterfire configure

# Verificar se google-services.json está em:
# android/app/google-services.json
```

### ❌ Backend não inicia (Docker)

**Solução:**
```bash
cd backend
docker-compose down
docker-compose up -d
docker-compose logs -f api
```

### ❌ Erro no build_runner

**Solução:**
```bash
dart run build_runner clean
dart run build_runner build --delete-conflicting-outputs
```

---

## 📝 RESUMO DOS COMANDOS ESSENCIAIS

```bash
# ============================================
# SETUP INICIAL (fazer uma vez)
# ============================================

# 1. Backend
cd backend
cp env.example .env
docker-compose up -d

# 2. Flutter
cd ..
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# ============================================
# RODAR O APP (sempre que for desenvolver)
# ============================================

# 1. Verificar se backend está rodando
cd backend
docker-compose ps

# 2. Rodar app
cd ..
flutter run

# ============================================
# PARAR TUDO
# ============================================

# Parar backend
cd backend
docker-compose down

# Parar app: Ctrl+C no terminal onde está rodando
```

---

## 🎯 PRÓXIMOS PASSOS

Depois que estiver rodando:

1. ✅ Teste todas as funcionalidades
2. ✅ Leia: `docs/FUNCIONALIDADES_IMPLEMENTADAS.md`
3. ✅ Veja: `docs/COMO_RODAR.md` (guia completo)
4. ✅ Publique: `docs/GUIA_PUBLICACAO_STORES.md`

---

## 📚 DOCUMENTAÇÃO COMPLETA

- **Guia Completo:** `docs/COMO_RODAR.md`
- **Funcionalidades:** `docs/FUNCIONALIDADES_IMPLEMENTADAS.md`
- **Publicação:** `docs/GUIA_PUBLICACAO_STORES.md`
- **DevOps:** `docs/DEVOPS_INFRA_ANALISE.md`

---

**🚀 Pronto! Agora é só rodar e desenvolver!**
