# 📱 Guia Completo: Publicar na Google Play Store e App Store

## ⚠️ IMPORTANTE: Docker vs App

### 🐳 Docker é para o BACKEND (API)
- **Docker NÃO é necessário** para publicar o app nas stores
- Docker é usado para **hospedar o backend** (API FastAPI) em servidores
- O app Flutter compila para arquivos nativos (AAB/IPA) que são enviados às stores

### 📦 O que sobe nas Stores:
- **Google Play Store**: Arquivo `.aab` (Android App Bundle) ou `.apk`
- **App Store**: Arquivo `.ipa` (iOS App Archive)

---

## 🎯 Visão Geral do Processo

```
┌─────────────────┐
│  App Flutter    │
│  (Código Fonte) │
└────────┬────────┘
         │
         ├─── Build Android ───> app-release.aab ───> Google Play Store
         │
         └─── Build iOS ───> Runner.ipa ───> App Store Connect
         
┌─────────────────┐
│  Backend API    │
│  (FastAPI)      │
└────────┬────────┘
         │
         └─── Docker ───> Hospedar em servidor (Railway, Render, AWS, etc)
```

---

## 📱 PARTE 1: Google Play Store (Android)

### ✅ Pré-requisitos

1. **Conta Google Play Console**
   - Acesse: https://play.google.com/console
   - Pague taxa única de $25 USD
   - Crie conta de desenvolvedor

2. **Java JDK** (para assinar o app)
   - JDK 11 ou superior

3. **Keystore** (chave de assinatura)
   - Arquivo `.jks` ou `.keystore` para assinar o app

---

### 🔐 PASSO 1: Criar Keystore (Chave de Assinatura)

**IMPORTANTE:** Guarde este arquivo e senhas com segurança! Você precisará deles para todas as atualizações.

```bash
# No diretório raiz do projeto
cd android

# Criar keystore
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# Você será perguntado:
# - Senha do keystore (guarde bem!)
# - Senha da chave (pode ser a mesma)
# - Nome completo
# - Unidade organizacional
# - Organização
# - Cidade
# - Estado
# - Código do país (BR para Brasil)
```

**Guarde em local seguro:**
- `upload-keystore.jks` (arquivo)
- Senha do keystore
- Senha da chave
- Alias: `upload`

---

### 📝 PASSO 2: Configurar Assinatura no Android

#### 2.1. Criar arquivo `key.properties`

```bash
# Criar arquivo android/key.properties
cd android
touch key.properties
```

Conteúdo do `key.properties`:
```properties
storePassword=sua-senha-do-keystore
keyPassword=sua-senha-da-chave
keyAlias=upload
storeFile=upload-keystore.jks
```

⚠️ **IMPORTANTE:** Adicione `key.properties` ao `.gitignore` (não commite senhas!)

#### 2.2. Atualizar `android/app/build.gradle.kts`

```kotlin
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

// Adicionar no início do arquivo
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.economizabr.economizabr"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.economizabr.economizabr"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // ADICIONAR: Configuração de signing
    signingConfigs {
        release {
            keyAlias = keystoreProperties['keyAlias']
            keyPassword = keystoreProperties['keyPassword']
            storeFile = keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword = keystoreProperties['storePassword']
        }
    }

    buildTypes {
        release {
            // Usar signing config de release
            signingConfig = signingConfigs.getByName("release")
            
            // Otimizações para release
            minifyEnabled = true
            shrinkResources = true
            proguardFiles = getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }
}

flutter {
    source = "../.."
}
```

#### 2.3. Criar `android/app/proguard-rules.pro`

```bash
touch android/app/proguard-rules.pro
```

Conteúdo:
```proguard
# Flutter
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }
```

---

### 🏗️ PASSO 3: Build do App para Release

```bash
# No diretório raiz do projeto
flutter clean
flutter pub get

# Build do AAB (Android App Bundle) - RECOMENDADO
flutter build appbundle --release

# OU Build do APK (alternativa)
flutter build apk --release
```

**Arquivos gerados:**
- AAB: `build/app/outputs/bundle/release/app-release.aab`
- APK: `build/app/outputs/flutter-apk/app-release.apk`

📦 **Use o AAB** (Android App Bundle) - é o formato recomendado pelo Google.

---

### 📤 PASSO 4: Publicar na Google Play Console

1. **Acesse Google Play Console**
   - https://play.google.com/console

2. **Criar App**
   - Clique em "Criar app"
   - Preencha:
     - Nome do app: "EconomizaBR"
     - Idioma padrão: Português (Brasil)
     - Tipo: App
     - Gratuito ou pago: Escolha
     - Declarações: Marque as opções necessárias

3. **Configurar Store Listing**
   - Ícone do app (512x512px)
   - Screenshots (pelo menos 2)
   - Descrição curta (80 caracteres)
   - Descrição completa
   - Categoria
   - Contato

4. **Configurar Conteúdo do App**
   - Política de privacidade (URL obrigatória)
   - Classificação de conteúdo
   - Preço e distribuição

5. **Criar Release**
   - Vá em "Produção" → "Criar nova versão"
   - Faça upload do arquivo `app-release.aab`
   - Adicione notas de versão
   - Salve e revisar

6. **Enviar para Revisão**
   - Clique em "Revisar versão"
   - O Google revisará (pode levar alguns dias)

---

## 🍎 PARTE 2: App Store (iOS)

### ✅ Pré-requisitos

1. **Conta Apple Developer**
   - Acesse: https://developer.apple.com
   - Pague $99 USD/ano
   - Crie conta de desenvolvedor

2. **Mac com Xcode**
   - Necessário para compilar iOS
   - Xcode 14+ recomendado

3. **Certificados e Provisioning Profiles**
   - Configurados no Apple Developer Portal

---

### 🔐 PASSO 1: Configurar Certificados iOS

1. **Acesse Apple Developer Portal**
   - https://developer.apple.com/account

2. **Criar App ID**
   - Certificates, Identifiers & Profiles
   - Identifiers → App IDs → +
   - Bundle ID: `com.economizabr.economizabr`
   - Capabilities: Marque as necessárias (Push Notifications, etc)

3. **Criar Certificado de Distribuição**
   - Certificates → +
   - Tipo: "Apple Distribution"
   - Faça upload do CSR (Certificate Signing Request)
   - Baixe o certificado

4. **Criar Provisioning Profile**
   - Profiles → +
   - Tipo: "App Store"
   - Selecione App ID
   - Selecione certificado
   - Baixe o profile

5. **Instalar no Xcode**
   - Abra Xcode
   - Preferences → Accounts → Adicione sua conta Apple
   - Xcode baixará automaticamente certificados e profiles

---

### 📝 PASSO 2: Configurar Xcode

1. **Abrir projeto no Xcode**
   ```bash
   cd ios
   open Runner.xcworkspace
   ```

2. **Configurar Signing & Capabilities**
   - Selecione projeto "Runner"
   - Target "Runner"
   - Aba "Signing & Capabilities"
   - Marque "Automatically manage signing"
   - Selecione seu Team (conta Apple Developer)
   - Bundle Identifier: `com.economizabr.economizabr`

3. **Configurar Version e Build**
   - General → Identity
   - Version: `1.0.0` (deve corresponder ao `pubspec.yaml`)
   - Build: `1` (incrementa a cada release)

---

### 🏗️ PASSO 3: Build do App para Release

#### Opção 1: Via Xcode (Recomendado)

1. **Abrir Xcode**
   ```bash
   cd ios
   open Runner.xcworkspace
   ```

2. **Selecionar dispositivo**
   - No topo do Xcode: "Any iOS Device (arm64)"

3. **Product → Archive**
   - Xcode compilará e criará archive
   - Aguarde conclusão

4. **Organizer**
   - Xcode abrirá Organizer automaticamente
   - Seu archive aparecerá lá

#### Opção 2: Via Terminal

```bash
# No diretório raiz do projeto
flutter clean
flutter pub get

# Build para iOS
flutter build ios --release

# Criar archive via Xcode (ainda necessário)
cd ios
xcodebuild -workspace Runner.xcworkspace \
           -scheme Runner \
           -configuration Release \
           -archivePath build/Runner.xcarchive \
           archive
```

---

### 📤 PASSO 4: Publicar na App Store Connect

1. **Acesse App Store Connect**
   - https://appstoreconnect.apple.com

2. **Criar App**
   - My Apps → +
   - Preencha:
     - Nome: "EconomizaBR"
     - Idioma primário: Português (Brasil)
     - Bundle ID: `com.economizabr.economizabr`
     - SKU: Identificador único

3. **Upload via Xcode**
   - No Xcode Organizer
   - Selecione seu archive
   - Clique "Distribute App"
   - Escolha "App Store Connect"
   - Siga o assistente
   - Xcode fará upload automaticamente

4. **OU Upload via Transporter**
   - Baixe Transporter (Mac App Store)
   - Exporte IPA do Xcode
   - Faça upload via Transporter

5. **Configurar App Store Listing**
   - Screenshots (vários tamanhos)
   - Descrição
   - Palavras-chave
   - Categoria
   - Política de privacidade (URL obrigatória)
   - Informações de suporte

6. **Submeter para Revisão**
   - Vá em "Versão para revisão"
   - Preencha informações
   - Adicione notas de versão
   - Envie para revisão
   - Apple revisará (pode levar alguns dias)

---

## 🐳 PARTE 3: Hospedar Backend (Docker)

O backend precisa estar hospedado em algum servidor para o app funcionar em produção.

### 🌐 Opções de Hospedagem

#### 1. **Railway** (Recomendado - Fácil)
```bash
# Instalar Railway CLI
npm i -g @railway/cli

# Login
railway login

# Inicializar projeto
cd backend
railway init

# Adicionar PostgreSQL
railway add postgresql

# Deploy
railway up
```

#### 2. **Render**
- Acesse: https://render.com
- Crie Web Service
- Conecte repositório GitHub
- Configure variáveis de ambiente
- Deploy automático

#### 3. **AWS/GCP/Azure**
- Use Docker Compose
- Configure EC2/Cloud Run/App Service
- Use `docker-compose.prod.yml`

#### 4. **Heroku**
```bash
# Instalar Heroku CLI
heroku login
heroku create economizabr-api
heroku addons:create heroku-postgresql
git push heroku main
```

---

### 🔧 Configurar Backend em Produção

1. **Variáveis de Ambiente**
   - Configure todas no painel do serviço
   - Use secrets manager se disponível

2. **URL da API**
   - Atualize no app Flutter
   - Use variável de ambiente ou compile-time

3. **CORS**
   - Configure `CORS_ORIGINS` com domínios exatos
   - Exemplo: `https://app.economizabr.com`

---

## 📋 Checklist Completo

### Android (Google Play)
- [ ] Conta Google Play Console criada ($25)
- [ ] Keystore criado e guardado com segurança
- [ ] `key.properties` configurado
- [ ] `build.gradle.kts` atualizado com signing
- [ ] AAB gerado (`flutter build appbundle --release`)
- [ ] App criado no Play Console
- [ ] Store listing completo (ícone, screenshots, descrição)
- [ ] Política de privacidade publicada
- [ ] Release criado e enviado para revisão

### iOS (App Store)
- [ ] Conta Apple Developer ($99/ano)
- [ ] App ID criado no Developer Portal
- [ ] Certificados e Provisioning Profiles configurados
- [ ] Xcode configurado com signing automático
- [ ] Archive criado no Xcode
- [ ] App criado no App Store Connect
- [ ] Store listing completo
- [ ] Política de privacidade publicada
- [ ] Build enviado para revisão

### Backend
- [ ] Backend hospedado em servidor
- [ ] Variáveis de ambiente configuradas
- [ ] CORS configurado corretamente
- [ ] URL da API atualizada no app
- [ ] Banco de dados configurado
- [ ] Migrations executadas
- [ ] Health check funcionando

---

## 🚨 Problemas Comuns

### Android
- **Erro de signing**: Verifique `key.properties` e senhas
- **AAB muito grande**: Use `flutter build appbundle --split-per-abi`
- **Erro de permissões**: Verifique `AndroidManifest.xml`

### iOS
- **Erro de certificado**: Verifique no Xcode → Preferences → Accounts
- **Erro de provisioning**: Recrie profile no Developer Portal
- **Archive falha**: Limpe build: `flutter clean && cd ios && pod install`

### Backend
- **CORS bloqueado**: Configure `CORS_ORIGINS` corretamente
- **Banco não conecta**: Verifique `DATABASE_URL`
- **Migrations falham**: Execute manualmente: `alembic upgrade head`

---

## 📚 Recursos Úteis

- [Flutter - Build and Release](https://docs.flutter.dev/deployment/android)
- [Google Play Console](https://play.google.com/console)
- [App Store Connect](https://appstoreconnect.apple.com)
- [Apple Developer](https://developer.apple.com)
- [Railway Docs](https://docs.railway.app)
- [Render Docs](https://render.com/docs)

---

## 💡 Dicas Finais

1. **Teste bem antes de publicar**
   - Teste em dispositivos reais
   - Teste todas as funcionalidades
   - Teste com backend em produção

2. **Prepare materiais com antecedência**
   - Screenshots (vários tamanhos)
   - Ícone do app
   - Descrição e marketing copy
   - Política de privacidade

3. **Backend primeiro**
   - Publique backend antes do app
   - Teste API em produção
   - Configure monitoramento

4. **Versionamento**
   - Use versionamento semântico
   - Incremente `versionCode` (Android) e `build` (iOS) a cada release

5. **Revisão pode demorar**
   - Google Play: 1-3 dias
   - App Store: 1-7 dias
   - Seja paciente e responda feedbacks rapidamente

---

**Boa sorte com a publicação! 🚀**
