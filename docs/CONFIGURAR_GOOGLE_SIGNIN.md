# 🔐 Configurar Google Sign-In no Firebase

## 📋 Informações que você já tem

Você já configurou o projeto no Firebase Console e tem estas informações:

- **Nome público do projeto:** `project-1071030284537`
- **E-mail de suporte:** `joaohenriqueoci@gmail.com`
- **ID do cliente da Web:** `1071030284537-f0k6bm9kqch3akks2o7ja96uvsbrjg9d.apps.googleusercontent.com`
- **Chave secreta do cliente da Web:** `F9:05:F8:AB:E3:77:6C:ED:F5:A6:BD:5D:39:50:B4:2B:8F:C7:AA:5E`

## ✅ O que fazer com essas informações

### 1. Credenciais do SDK da Web (já configuradas)

✅ **Essas credenciais já estão configuradas no Firebase Console** e serão usadas automaticamente quando você:
- Configurar o `google-services.json` no Android
- Configurar o `GoogleService-Info.plist` no iOS

**Você NÃO precisa adicionar essas credenciais manualmente no código!** O Firebase SDK usa automaticamente.

### 2. SHA-1 para Android (PRECISA FAZER)

⚠️ **IMPORTANTE:** Você precisa adicionar o SHA-1 no Firebase Console para o Google Sign-In funcionar no Android.

#### Passo 1: Resolver o problema do Java

Primeiro, você precisa resolver o problema do Java 25 (veja `docs/SOLUCAO_JAVA.md`):

1. Instalar Java 17 ou 21
2. Configurar JAVA_HOME
3. Depois executar: `cd android && .\gradlew signingReport`

#### Passo 2: Obter o SHA-1

Depois de resolver o Java, execute:

```powershell
cd android
.\gradlew signingReport
```

Você verá uma saída como:

```
Variant: debug
Config: debug
Store: C:\Users\...\.android\debug.keystore
Alias: AndroidDebugKey
MD5: XX:XX:XX:...
SHA1: XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX:XX
SHA-256: XX:XX:XX:...
Valid until: ...
```

**Copie o valor do SHA1** (formato: `XX:XX:XX:...`)

#### Passo 3: Adicionar SHA-1 no Firebase Console

1. Acesse: https://console.firebase.google.com
2. Selecione seu projeto: `project-1071030284537`
3. Vá em **Configurações do projeto** (ícone de engrenagem)
4. Clique em **Seus apps**
5. Selecione o app **Android**
6. Role até **Impressões digitais do certificado SHA**
7. Clique em **Adicionar impressão digital**
8. Cole o SHA-1 que você copiou
9. Clique em **Salvar**

#### Passo 4: SHA-1 para Release (quando for publicar)

Quando for gerar o APK/AAB para produção, você precisará adicionar também o SHA-1 do keystore de release:

```powershell
# Depois de criar o keystore de release
keytool -list -v -keystore upload-keystore.jks -alias upload
```

Adicione esse SHA-1 também no Firebase Console.

---

## 🔍 Verificar se está configurado corretamente

### No Firebase Console:

1. **Authentication → Sign-in method**
   - ✅ Google deve estar **Ativado**
   - ✅ Email de suporte configurado: `joaohenriqueoci@gmail.com`

2. **Configurações do projeto → Seus apps → Android**
   - ✅ SHA-1 adicionado (depois de executar `gradlew signingReport`)
   - ✅ `google-services.json` baixado e colocado em `android/app/`

### No código:

O código já está pronto! O `google_sign_in` package usa automaticamente as credenciais do `google-services.json`.

**Arquivos relevantes:**
- `lib/data/repositories/auth_repository_impl.dart` - Implementação do Google Sign-In
- `lib/presentation/pages/auth/login_page.dart` - Botão de login com Google
- `android/app/google-services.json` - Configuração do Firebase (precisa baixar)

---

## 🚨 Problemas comuns

### "Google Sign-In não funciona"

1. ✅ Verifique se o SHA-1 está adicionado no Firebase Console
2. ✅ Verifique se o `google-services.json` está em `android/app/`
3. ✅ Verifique se o package name está correto: `com.economizabr.economizabr`
4. ✅ Limpe e reconstrua o projeto:
   ```powershell
   flutter clean
   flutter pub get
   cd android
   .\gradlew clean
   ```

### "Erro ao fazer login com Google"

- Verifique se o Google Sign-In está ativado no Firebase Console
- Verifique se o email de suporte está configurado
- Verifique os logs do Firebase Console para ver erros específicos

---

## 📝 Resumo do que falta fazer

- [ ] Resolver problema do Java 25 (instalar Java 17/21)
- [ ] Executar `gradlew signingReport` para obter SHA-1
- [ ] Adicionar SHA-1 no Firebase Console
- [ ] Baixar `google-services.json` do Firebase Console
- [ ] Colocar `google-services.json` em `android/app/`
- [ ] Testar login com Google no app

---

**Nota:** As credenciais do SDK da Web que você viu no Firebase Console são usadas automaticamente e não precisam ser configuradas manualmente no código.
