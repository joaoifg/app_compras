# 📱 Como Adicionar SHA-1 no Firebase Console - Passo a Passo

## 🎯 Objetivo
Adicionar o SHA-1 no Firebase Console para ativar o Google Sign-In no Android.

## 📋 Seu SHA-1
```
F9:05:F8:AB:E3:77:6C:ED:F5:A6:BD:5D:39:50:B4:2B:8F:C7:AA:5E
```

---

## 🚀 Passo a Passo Detalhado

### PASSO 1: Abrir Configurações do Projeto

Na tela inicial do Firebase Console que você está vendo:

1. **Procure no canto superior esquerdo** (ao lado do nome do projeto)
2. **Clique no ícone de ENGRENAGEM ⚙️** (Configurações do projeto)
   - Está ao lado do nome "appcompras" ou "project-1071030284537"
   - Ou procure por "⚙️ Configurações do projeto"

### PASSO 2: Ir para "Seus apps"

Na página de Configurações:

1. **Procure a seção "Seus apps"** ou "Your apps"
2. Você verá os apps registrados (Android, iOS, Web)
3. **Clique no app Android** (ícone do robô 🤖 ou "Android")

### PASSO 3: Adicionar SHA-1

Na página do app Android:

1. **Role a página para baixo** até encontrar:
   - "Impressões digitais do certificado SHA" ou
   - "SHA certificate fingerprints" ou
   - "Certificados SHA"

2. Você verá uma lista (pode estar vazia) e um botão:
   - **"Adicionar impressão digital"** ou
   - **"Add fingerprint"** ou
   - **"+"** (botão de adicionar)

3. **Clique nesse botão**

4. **Cole o SHA-1:**
   ```
   F9:05:F8:AB:E3:77:6C:ED:F5:A6:BD:5D:39:50:B4:2B:8F:C7:AA:5E
   ```

5. **Clique em "Salvar"** ou "Save"

### PASSO 4: Baixar google-services.json

Na mesma página do app Android:

1. **Procure o botão:**
   - **"Baixar google-services.json"** ou
   - **"Download google-services.json"** ou
   - Um botão de download 📥

2. **Clique para baixar**

3. **Mova o arquivo baixado para:**
   ```
   android/app/google-services.json
   ```
   (Substitua o arquivo se já existir)

---

## 🔍 Se Não Encontrar o App Android

Se você não vir o app Android na lista:

### Criar Novo App Android:

1. Na página de **Configurações do projeto**
2. Na seção **"Seus apps"**
3. Clique em **"Adicionar app"** ou **"Add app"**
4. Escolha o ícone **Android** 🤖
5. Preencha:
   - **Nome do pacote Android:** `com.economizabr.economizabr`
   - **Apelido do app:** `EconomizaBR Android` (opcional)
6. Clique em **"Registrar app"**
7. **Pule a etapa de baixar o google-services.json** por enquanto
8. Agora você verá a opção de adicionar SHA-1

---

## ✅ Verificar se Funcionou

Após adicionar o SHA-1:

1. Volte para a página do app Android
2. Role até "Impressões digitais do certificado SHA"
3. Você deve ver o SHA-1 listado:
   ```
   F9:05:F8:AB:E3:77:6C:ED:F5:A6:BD:5D:39:50:B4:2B:8F:C7:AA:5E
   ```

---

## 🎯 Caminho Completo (Resumo)

```
Firebase Console
  └─ ⚙️ Configurações do projeto (ícone de engrenagem)
      └─ Seus apps
          └─ App Android 🤖
              └─ Impressões digitais do certificado SHA
                  └─ Adicionar impressão digital
                      └─ Colar SHA-1 → Salvar
```

---

## 📸 Onde Está Cada Coisa

### Ícone de Engrenagem ⚙️
- **Localização:** Canto superior esquerdo, ao lado do nome do projeto
- **Texto:** "Configurações do projeto" ou "Project settings"

### Seus Apps
- **Localização:** Primeira seção na página de Configurações
- **O que ver:** Lista com ícones Android 🤖, iOS 🍎, Web 🌐

### SHA-1
- **Localização:** Na página do app Android, role para baixo
- **Título:** "Impressões digitais do certificado SHA" ou "SHA certificate fingerprints"

---

## ⚠️ Dica Importante

Se você estiver usando o Firebase Console em português:
- Procure por "**Impressões digitais**" ou "**Certificados SHA**"
- O botão será "**Adicionar impressão digital**"

Se estiver em inglês:
- Procure por "**SHA certificate fingerprints**"
- O botão será "**Add fingerprint**"

---

**Pronto! Depois de adicionar o SHA-1 e baixar o google-services.json, o Google Sign-In estará configurado!** 🎉
