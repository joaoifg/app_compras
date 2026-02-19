# Como rodar e testar o EconomizaBR

## 1. Rodar o app Flutter

### Pré-requisito
- Flutter instalado (`flutter doctor` sem erros críticos)
- Na pasta **raiz do projeto** (onde está `pubspec.yaml`), não dentro de `backend`

### Web (Chrome) – mais rápido para testar o visual
```powershell
cd C:\Users\style\Documents\app_compras
flutter pub get
flutter run -d chrome
```
Abre o Chrome com o app. Use **hot reload** (tecla `r` no terminal) após mudanças.

### Android (emulador ou celular)
```powershell
flutter devices
flutter run -d <id_do_dispositivo>
```
Ex.: `flutter run -d emulator-5554`

### iOS (apenas no macOS)
```powershell
flutter run -d ios
```

---

## 2. Rodar o backend (para login, listas e preços)

O app precisa da API para: login/cadastro, listas, produtos, preços, score.

### Com Docker (recomendado)
```powershell
cd C:\Users\style\Documents\app_compras\backend
docker-compose up -d
```
Isso sobe PostgreSQL e a API. A API fica em **http://localhost:8000** (ou na porta configurada no `docker-compose`).

### Sem Docker (Python local)
```powershell
cd backend
python -m venv venv
.\venv\Scripts\Activate
pip install -r requirements.txt
# Configure .env (DATABASE_URL, FIREBASE_CREDENTIALS_PATH, etc.)
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### Conferir se a API está no ar
- Navegador: http://localhost:8000  
- Docs: http://localhost:8000/docs  

---

## 3. URL da API no app (Web)

Na **web**, o app usa `localhost` para a API. Confira em:

- `lib/core/constants/app_constants.dart` → `apiBaseUrl` (ex.: `http://localhost:8000/api/v1`)

Se a API estiver em outra máquina ou porta, ajuste esse valor (e CORS no backend se necessário).

---

## 4. Checklist rápido de teste (após o redesign)

- [ ] **Login:** abrir app → tela de login com gradiente e card; login com email ou Google.
- [ ] **Onboarding:** na primeira vez após login, tela “Crie listas…” e botão Começar.
- [ ] **Home:** hero com saudação, card de economia (ex.: R$ 47,90), grid de ações, lista ativa (se houver), ofertas, supermercados, dica do dia.
- [ ] **Bottom nav:** Início, Listas, Escanear, Perfil – troca de tela e indicador verde.
- [ ] **Listas:** header com gradiente, cards de lista com progresso, FAB para criar lista.
- [ ] **Detalhe da lista:** header com stats, total estimado, itens com checkbox e cards.
- [ ] **Perfil:** avatar, stats (Pontos, Nível, etc.), badges, configurações e tema.
- [ ] **Tema:** alternar claro/escuro no perfil e ver se as telas seguem o tema.

---

## 5. Se der erro ao rodar

1. **`flutter pub get`** e de novo **`flutter run -d chrome`**.
2. **Limpar e rodar:** `flutter clean` → `flutter pub get` → `flutter run -d chrome`.
3. **Erro no `api_client.g.dart`:** é arquivo gerado. Rode:
   ```powershell
   dart run build_runner build --delete-conflicting-outputs
   ```
4. **API inacessível (web):** confirme que o backend está em `http://localhost:8000` e que CORS está habilitado para a origem do app (ex.: `http://localhost:XXXX`).

---

## Resumo em uma linha

**Só visual:** `flutter run -d chrome`  
**App completo (com login e listas):** subir o backend (`docker-compose up -d` no `backend`) e depois `flutter run -d chrome`.
