# Como Rodar o EconomizaBR

Guia completo para subir o sistema em ambiente local (desenvolvimento) e no celular.

---

## Pre-requisitos

### Ferramentas Necessarias

| Ferramenta | Versao Minima | Download |
|------------|---------------|----------|
| Flutter SDK | 3.8.1+ | https://flutter.dev/docs/get-started/install |
| Dart SDK | 3.8.1+ | (incluso no Flutter) |
| Python | 3.10+ | https://python.org/downloads |
| Docker + Docker Compose | 20.10+ | https://docker.com/get-started |
| Git | 2.30+ | https://git-scm.com |
| Android Studio ou VS Code | Qualquer | https://developer.android.com/studio |

### Contas Necessarias

| Servico | Para que | Link |
|---------|----------|------|
| Firebase | Autenticacao (email, Google, Apple) | https://console.firebase.google.com |
| Google Cloud | Google Sign-In (OAuth) | https://console.cloud.google.com |
| Apple Developer | Apple Sign-In (apenas iOS) | https://developer.apple.com |

---

## Passo 1: Clonar o Repositorio

```bash
git clone <url-do-repositorio>
cd app_compras
```

---

## Passo 2: Configurar o Firebase

Este e o passo mais importante. Sem Firebase, a autenticacao nao funciona.

### 2.1 Criar Projeto no Firebase Console

1. Acesse https://console.firebase.google.com
2. Clique em "Adicionar projeto"
3. Nome: `EconomizaBR`
4. Desative o Google Analytics (opcional para dev)
5. Clique em "Criar projeto"

### 2.2 Ativar Authentication

1. No painel do Firebase, va em **Authentication > Sign-in method**
2. Ative os provedores:
   - **Email/Senha** - Ativar
   - **Google** - Ativar (configure o email de suporte)
   - **Apple** - Ativar (requer Apple Developer Account, apenas para iOS)

### 2.3 Registrar App Android

1. No Firebase Console, clique no icone Android
2. Package name: `com.economizabr.app` (verifique em `android/app/build.gradle`)
3. Apelido: `EconomizaBR Android`
4. SHA-1: (necessario para Google Sign-In)
   ```bash
   # No Windows:
   cd android
   gradlew signingReport
   # Copie o SHA1 do "debug" variant
   ```
5. Baixe o `google-services.json`
6. Coloque em: `android/app/google-services.json`

### 2.4 Registrar App iOS (se for rodar no iOS)

1. No Firebase Console, clique no icone iOS
2. Bundle ID: `com.economizabr.app` (verifique em Xcode)
3. Baixe o `GoogleService-Info.plist`
4. Coloque em: `ios/Runner/GoogleService-Info.plist`

### 2.5 Gerar firebase_options.dart

```bash
# Instale o FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure (selecione seu projeto Firebase)
flutterfire configure
```

Isso gera automaticamente `lib/firebase_options.dart`.

### 2.6 Baixar Credencial Admin SDK (para o Backend)

1. No Firebase Console, va em **Configuracoes do Projeto > Contas de servico**
2. Clique em "Gerar nova chave privada"
3. Salve o arquivo como: `backend/firebase-admin-sdk.json`

**IMPORTANTE:** Nunca commite esse arquivo! Ele ja esta no .gitignore.

---

## Passo 3: Subir o Backend

### Opcao A: Com Docker (Recomendado)

```bash
cd backend

# Copie o arquivo de variaveis de ambiente
cp env.example .env

# Edite o .env se necessario (os defaults funcionam para dev)
# nano .env

# Suba os containers (PostgreSQL + API)
docker-compose up -d

# Verifique se esta rodando
docker-compose ps

# Veja os logs
docker-compose logs -f api
```

A API estara disponivel em: http://localhost:8000
Documentacao Swagger: http://localhost:8000/docs

### Opcao B: Sem Docker (Manual)

#### 3.1 Instalar PostgreSQL

1. Baixe e instale: https://postgresql.org/download
2. Crie o banco de dados:
   ```sql
   CREATE USER economizabr WITH PASSWORD 'economizabr123';
   CREATE DATABASE economizabr OWNER economizabr;
   ```

#### 3.2 Configurar o Backend

```bash
cd backend

# Crie um virtual environment
python -m venv venv

# Ative o venv
# Windows:
venv\Scripts\activate
# Linux/Mac:
source venv/bin/activate

# Instale as dependencias
pip install -r requirements.txt

# Copie e edite o .env
cp env.example .env
# Edite DATABASE_URL para apontar para seu PostgreSQL local:
# DATABASE_URL=postgresql://economizabr:economizabr123@localhost:5432/economizabr
```

#### 3.3 Rodar o Backend

```bash
# Com o venv ativado:
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

### Verificar se o Backend Funciona

```bash
# Health check
curl http://localhost:8000/health
# Deve retornar: {"status":"healthy"}

# Abra no navegador
# http://localhost:8000/docs  (Swagger UI com todos os endpoints)
```

---

## Passo 4: Configurar o Flutter

### 4.1 Instalar Dependencias

```bash
cd app_compras  # raiz do projeto

flutter pub get
```

### 4.2 Gerar Codigo (build_runner)

Necessario para Freezed models, Retrofit client e Hive adapters:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Isso gera todos os arquivos `.freezed.dart`, `.g.dart` e `api_client.g.dart`.

### 4.3 Configurar URL da API

Edite `lib/core/constants/app_constants.dart`:

```dart
// Para emulador Android (ja e o default):
static const String baseUrl = 'http://10.0.2.2:8000/api/v1';

// Para dispositivo fisico Android (use o IP da sua maquina):
// static const String baseUrl = 'http://192.168.1.XXX:8000/api/v1';

// Para simulador iOS:
// static const String baseUrl = 'http://localhost:8000/api/v1';

// Para dispositivo fisico iOS (use o IP da sua maquina):
// static const String baseUrl = 'http://192.168.1.XXX:8000/api/v1';
```

**Dica:** Para descobrir o IP da sua maquina:
```bash
# Windows:
ipconfig
# Linux/Mac:
ifconfig
```

---

## Passo 5: Rodar no Celular/Emulador

### Opcao A: Emulador Android

```bash
# Liste os emuladores disponiveis
flutter emulators

# Inicie um emulador
flutter emulators --launch <nome_do_emulador>

# Ou abra o Android Studio > Device Manager > Crie/inicie um AVD

# Rode o app
flutter run
```

### Opcao B: Dispositivo Fisico Android

1. Ative **Opcoes de Desenvolvedor** no celular:
   - Configuracoes > Sobre o telefone > toque 7x no "Numero da versao"
2. Ative **Depuracao USB**:
   - Configuracoes > Opcoes de desenvolvedor > Depuracao USB
3. Conecte o celular via USB
4. Aceite a permissao de depuracao no celular
5. Verifique a conexao:
   ```bash
   flutter devices
   # Deve mostrar seu dispositivo
   ```
6. **IMPORTANTE:** Altere a URL da API para o IP da sua maquina (nao use `10.0.2.2`)
7. Rode:
   ```bash
   flutter run
   ```

### Opcao C: Simulador iOS (apenas macOS)

```bash
# Abra o simulador
open -a Simulator

# Rode o app
flutter run
```

### Opcao D: Dispositivo Fisico iOS (apenas macOS)

1. Abra `ios/Runner.xcworkspace` no Xcode
2. Configure o Team (Signing & Capabilities)
3. Conecte o iPhone via USB
4. Confie no computador no iPhone
5. Rode:
   ```bash
   flutter run
   ```

---

## Passo 6: Rodar os Testes

### Testes do Backend

```bash
cd backend

# Se estiver usando Docker, pare o container da API primeiro
# Os testes usam SQLite in-memory, nao precisam do PostgreSQL

# Com venv ativado:
DATABASE_URL="sqlite:///./test.db" SECRET_KEY="test-secret" python -m pytest tests/ -v

# Windows PowerShell:
$env:DATABASE_URL="sqlite:///./test.db"; $env:SECRET_KEY="test-secret"; python -m pytest tests/ -v
```

Resultado esperado: **54 testes passando**.

### Testes do Flutter

```bash
cd app_compras  # raiz do projeto
flutter test
```

---

## Resumo dos Comandos

```bash
# 1. Backend (com Docker)
cd backend
cp env.example .env
docker-compose up -d

# 2. Flutter
cd ..
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# 3. Rodar o app
flutter run

# 4. Testes backend
cd backend
DATABASE_URL="sqlite:///./test.db" SECRET_KEY="test" python -m pytest tests/ -v

# 5. Testes Flutter
cd ..
flutter test
```

---

## Troubleshooting

### "Firebase not initialized"
- Verifique se `google-services.json` (Android) ou `GoogleService-Info.plist` (iOS) estao nos lugares certos
- Execute `flutterfire configure` novamente

### "Connection refused" ao abrir o app
- Verifique se o backend esta rodando: `curl http://localhost:8000/health`
- No emulador Android, a URL deve ser `http://10.0.2.2:8000/api/v1` (nao `localhost`)
- No dispositivo fisico, use o IP da maquina na rede local

### "Could not resolve host" no dispositivo fisico
- O celular e o computador devem estar na mesma rede Wi-Fi
- Verifique o firewall - a porta 8000 deve estar liberada
- Teste: no navegador do celular, acesse `http://SEU_IP:8000/docs`

### Erro no build_runner
- Limpe e tente novamente:
  ```bash
  dart run build_runner clean
  dart run build_runner build --delete-conflicting-outputs
  ```

### PostgreSQL nao conecta (Docker)
- Verifique se o Docker esta rodando
- Tente: `docker-compose down -v && docker-compose up -d`
- Veja os logs: `docker-compose logs postgres`

### Google Sign-In nao funciona
- Verifique se o SHA-1 foi adicionado no Firebase Console
- Para debug, use o SHA-1 do keystore de debug:
  ```bash
  cd android && gradlew signingReport
  ```
- Adicione o SHA-1 no Firebase Console > Configuracoes > Apps Android

### Apple Sign-In nao funciona
- Requer Apple Developer Account ($99/ano)
- Deve ser configurado no Xcode: Signing & Capabilities > + Sign In with Apple
- Deve ser ativado no Firebase Console > Authentication > Apple

---

## Estrutura de Pastas

```
app_compras/
├── backend/                    # API FastAPI
│   ├── app/
│   │   ├── api/routes/         # Endpoints da API
│   │   ├── models/             # Models SQLAlchemy
│   │   ├── schemas/            # Schemas Pydantic
│   │   ├── config.py           # Configuracoes
│   │   ├── database.py         # Conexao DB
│   │   └── main.py             # App FastAPI
│   ├── tests/                  # Testes do backend
│   ├── docker-compose.yml      # Docker dev
│   ├── Dockerfile
│   ├── requirements.txt
│   └── env.example             # Modelo de .env
├── lib/                        # App Flutter
│   ├── core/                   # Theme, router, constants, services
│   ├── data/                   # Models, repositories impl, API client
│   ├── domain/                 # Entities, repository interfaces
│   └── presentation/           # Pages, providers
├── test/                       # Testes Flutter
├── android/                    # Config nativa Android
├── ios/                        # Config nativa iOS
├── pubspec.yaml                # Dependencias Flutter
└── docs/                       # Documentacao
```
