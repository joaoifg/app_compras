# ✅ SHA-1 Obtido com Sucesso!

## 📋 Seu SHA-1 para Firebase

**SHA-1 (Debug):**
```
F9:05:F8:AB:E3:77:6C:ED:F5:A6:BD:5D:39:50:B4:2B:8F:C7:AA:5E
```

## 🔧 Próximos Passos

### 1. Adicionar SHA-1 no Firebase Console

1. Acesse: https://console.firebase.google.com
2. Selecione seu projeto: `project-1071030284537`
3. Vá em **Configurações do projeto** (ícone de engrenagem no canto superior esquerdo)
4. Clique em **Seus apps**
5. Selecione o app **Android**
6. Role até a seção **"Impressões digitais do certificado SHA"**
7. Clique em **"Adicionar impressão digital"**
8. Cole o SHA-1: `F9:05:F8:AB:E3:77:6C:ED:F5:A6:BD:5D:39:50:B4:2B:8F:C7:AA:5E`
9. Clique em **Salvar**

### 2. Baixar google-services.json

1. Ainda na página do app Android no Firebase Console
2. Clique em **"Baixar google-services.json"**
3. Salve o arquivo em: `android/app/google-services.json`

### 3. Verificar se o Google Sign-In está ativado

1. No Firebase Console, vá em **Authentication** → **Sign-in method**
2. Verifique se **Google** está **Ativado**
3. Se não estiver, clique em **Google** → **Ativar** → **Salvar**

### 4. Testar o Login com Google

Após adicionar o SHA-1 e baixar o `google-services.json`:

```powershell
# Limpar e reconstruir
flutter clean
flutter pub get
cd android
.\gradlew clean

# Rodar o app
cd ..
flutter run
```

---

## ✅ O que foi corrigido

- ✅ Java 17 instalado e funcionando
- ✅ SHA-1 obtido com sucesso
- ✅ Android NDK atualizado para versão 27.0.12077973

---

## 📝 Notas Importantes

- Este SHA-1 é do keystore de **debug** (desenvolvimento)
- Quando for publicar na Play Store, você precisará adicionar também o SHA-1 do keystore de **release**
- O SHA-1 precisa ser adicionado no Firebase Console para o Google Sign-In funcionar

---

**Próximo passo:** Adicione o SHA-1 no Firebase Console e baixe o `google-services.json`!
