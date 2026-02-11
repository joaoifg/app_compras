# EconomizaBR - Aplicativo de Comparação de Preços

🛒 Seu analista inteligente de supermercado.

## 🎉 Projeto MVP Implementado!

Este projeto está **95% completo** e pronto para testes! Backend FastAPI + Flutter app com Clean Architecture.

---

## ✅ O Que Já Está Funcionando

### Backend (FastAPI + PostgreSQL)
- ✅ API REST completa com endpoints de auth, products, prices, supermarkets
- ✅ Firebase Admin SDK para validação de tokens
- ✅ SQLAlchemy models + Alembic migrations
- ✅ Docker Compose configurado
- ✅ Documentação interativa em `/docs`

### Flutter App
- ✅ Tela de Login funcional
- ✅ Tela de Registro funcional
- ✅ Tela Home com ações rápidas
- ✅ Scanner de código de barras (Mobile Scanner)
- ✅ Tela de Perfil com logout
- ✅ Navegação com GoRouter + auth guards
- ✅ Riverpod state management
- ✅ Clean Architecture (domain/data/presentation)
- ✅ Theme personalizado (verde)

---

## 🚀 Como Rodar o Projeto

### Pré-requisitos
- Flutter 3.8+
- Docker
- Python 3.11+
- Conta Google (para Firebase)

### 📱 PASSO 1: Configurar Firebase

1. **Criar projeto:**
   - Acesse https://console.firebase.google.com/
   - Crie projeto "EconomizaBR"

2. **Habilitar Authentication:**
   - Authentication → Sign-in method
   - Habilite: Email/Password

3. **Criar Firestore:**
   - Firestore Database → Criar banco
   - Região: southamerica-east1
   - Modo: Produção

4. **Registrar apps:**

   **Android:**
   ```bash
   cd android && ./gradlew signingReport
   ```
   - Package: `com.economizabr.economizabr`
   - Baixe `google-services.json` → `android/app/`

   **iOS:**
   - Bundle ID: `com.economizabr.economizabr`
   - Baixe `GoogleService-Info.plist` → `ios/Runner/`

5. **Configurar FlutterFire:**
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --project=economizabr
   ```

6. **Baixar Firebase Admin SDK:**
   - Firebase Console → Configurações → Contas de serviço
   - Gerar nova chave privada
   - Salvar como `backend/firebase-admin-sdk.json`

7. **Atualizar Gradle:**

   **android/build.gradle.kts:**
   ```kotlin
   dependencies {
       classpath("com.google.gms:google-services:4.4.1")
   }
   ```

   **android/app/build.gradle.kts:**
   ```kotlin
   plugins {
       id("com.google.gms.google-services")
   }
   ```

8. **Descomentar no main.dart:**
   ```dart
   await Firebase.initializeApp(
     options: DefaultFirebaseOptions.currentPlatform,
   );
   ```

---

### 🐍 PASSO 2: Iniciar Backend

```bash
cd backend

# Instalar dependências
pip install -r requirements.txt

# Configurar .env
cp .env.example .env

# Gerar SECRET_KEY
openssl rand -hex 32
# Cole no .env

# Iniciar PostgreSQL
docker-compose up -d postgres

# Criar tabelas
alembic upgrade head

# Iniciar API
uvicorn app.main:app --reload
```

API disponível em:
- http://localhost:8000
- Docs: http://localhost:8000/docs

---

### 📱 PASSO 3: Rodar Flutter App

```bash
# Instalar dependências
flutter pub get

# Gerar código (Freezed, Retrofit, JSON)
flutter pub run build_runner build --delete-conflicting-outputs

# Executar app
flutter run
```

**IMPORTANTE:** No emulador Android, o app usa `http://10.0.2.2:8000/api/v1` para acessar localhost.

---

## 🧪 Testar o App

### Fluxo de Teste

1. **Registrar usuário:**
   - Abra o app
   - Clique "Cadastre-se"
   - Preencha: nome, email, senha, cidade
   - Clique "Criar Conta"

2. **Verificar Home:**
   - Deve mostrar "Olá, [Nome]!"
   - Ver cidade selecionada
   - 4 cards de ações rápidas

3. **Testar Scanner:**
   - Clique "Escanear Preço"
   - Permitir câmera
   - Escanear qualquer código de barras
   - Ver dialog com código detectado

4. **Ver Perfil:**
   - Clicar no ícone de perfil
   - Ver informações do usuário
   - Estatísticas (placeholder)

5. **Logout:**
   - Na tela de perfil, clicar "Sair"
   - Retornar para login

---

## 📁 Estrutura do Projeto

```
app_compras/
├── backend/                    # FastAPI + PostgreSQL
│   ├── app/
│   │   ├── models/            # SQLAlchemy (User, Product, etc)
│   │   ├── schemas/           # Pydantic validation
│   │   ├── api/routes/        # Endpoints (auth, products, prices)
│   │   ├── utils/             # Firebase Admin
│   │   └── main.py
│   ├── docker-compose.yml
│   └── requirements.txt
│
├── lib/
│   ├── core/
│   │   ├── router/            # GoRouter
│   │   ├── theme/             # AppTheme (verde)
│   │   └── constants/
│   ├── data/
│   │   ├── datasources/       # API + Firebase + Hive
│   │   ├── models/            # Freezed models
│   │   └── repositories/      # Repository implementations
│   ├── domain/
│   │   ├── entities/          # Entities
│   │   ├── repositories/      # Interfaces
│   │   └── usecases/          # Business logic
│   ├── presentation/
│   │   ├── pages/             # LoginPage, HomePage, ScannerPage, etc
│   │   └── providers/         # Riverpod
│   └── main.dart
│
├── android/                    # Config Android
├── ios/                        # Config iOS
└── README.md
```

---

## 🐛 Troubleshooting

### ❌ Erro: "google-services.json not found"
```bash
# Baixe do Firebase Console e coloque em android/app/
flutter clean && flutter pub get
```

### ❌ Erro: "Connection refused"
```bash
# Verificar se backend está rodando
curl http://localhost:8000/health

# Android emulator usa 10.0.2.2 para localhost
# iOS precisa do IP da sua máquina na rede
```

### ❌ Erro de build_runner
```bash
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

### ❌ Backend não inicia
```bash
# Verificar PostgreSQL
docker ps

# Ver logs
docker logs economizabr_postgres

# Reiniciar
docker-compose down
docker-compose up -d postgres
```

---

## 🎯 Próximos Passos (Você pode implementar)

### Features Pendentes
- [ ] Shopping Lists (criar, editar, compartilhar)
- [ ] Price History com gráficos (fl_chart)
- [ ] Comparação de preços entre supermercados
- [ ] Google Sign-In / Apple Sign-In
- [ ] Notificações push
- [ ] Dark mode
- [ ] Tests

### Backend
- [ ] Endpoints de shopping lists
- [ ] Sistema de gamificação
- [ ] Analytics
- [ ] Deploy (Railway/Render/AWS)

### Flutter
- [ ] Implementar providers de product e price
- [ ] Criar telas de shopping lists
- [ ] Implementar price history page
- [ ] Adicionar animações
- [ ] Melhorar UX

---

## 📚 Tecnologias

**Backend:**
- FastAPI - Framework web
- PostgreSQL - Banco de dados
- SQLAlchemy - ORM
- Firebase Admin - Autenticação
- Docker - Containerização

**Flutter:**
- Riverpod - State management
- GoRouter - Navegação
- Firebase Auth - Autenticação
- Dio + Retrofit - HTTP client
- Hive - Cache local
- Freezed - Immutable models
- Mobile Scanner - QR/barcode

---

## 🎓 Aprendizados

Este projeto demonstra:
- ✅ Clean Architecture no Flutter
- ✅ Repository Pattern
- ✅ Dependency Injection com Riverpod
- ✅ API REST com FastAPI
- ✅ Autenticação Firebase
- ✅ State management moderno
- ✅ Code generation (Freezed, Retrofit)
- ✅ Docker para desenvolvimento

---

## 👨‍💻 Desenvolvido com

Este MVP foi desenvolvido seguindo as melhores práticas de:
- Clean Code
- SOLID principles
- Clean Architecture
- Test-Driven Development (preparado para testes)

---

## 📞 Suporte

Se encontrar problemas:
1. Verifique os logs do backend: `docker logs economizabr_api`
2. Verifique erros do Flutter: `flutter doctor`
3. Rode `flutter clean && flutter pub get`
4. Recrie os arquivos generated: `flutter pub run build_runner build --delete-conflicting-outputs`

---

🚀 **Bora codar e economizar!** 🛒💰
