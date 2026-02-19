# Corrigir 401 após login (Firebase no backend)

## Problema

Nos logs da API aparece:
- `Warning: Firebase credentials file not found at ./firebase-admin-sdk.json`
- `POST /api/v1/auth/register → 401 Unauthorized`
- `GET /api/v1/auth/me → 401 Unauthorized`

O backend não consegue **validar o token do Firebase** sem o arquivo de credenciais. Por isso devolve 401 e a Home/Perfil ficam em branco.

---

## Solução

### 1. Baixar o arquivo de credenciais do Firebase

1. Acesse: https://console.firebase.google.com  
2. Selecione o projeto **appcompras**  
3. **Configurações do projeto** (ícone de engrenagem) → **Contas de serviço**  
4. Clique em **Gerar nova chave privada** e confirme  
5. Será baixado um JSON (ex.: `appcompras-62bc1-firebase-adminsdk-xxxxx.json`)

### 2. Colocar o arquivo na pasta do backend

- **Renomeie** o arquivo para: `firebase-admin-sdk.json`  
- **Mova** para a pasta do backend:
  ```
  C:\Users\style\Documents\app_compras\backend\firebase-admin-sdk.json
  ```

### 3. Reiniciar a API no Docker

Na pasta **backend**:

```powershell
cd C:\Users\style\Documents\app_compras\backend
docker-compose restart api
```

Ou subir de novo:

```powershell
docker-compose up -d
```

### 4. Testar de novo

No app (Chrome), faça logout e login de novo com Google. A Home e o Perfil devem carregar normalmente.

---

## Ver logs (sempre na pasta backend)

```powershell
cd C:\Users\style\Documents\app_compras\backend
docker-compose logs -f api
```

---

## Segurança

- **Não commite** `firebase-admin-sdk.json` no Git (ele já deve estar no `.gitignore`).
- Esse arquivo dá acesso ao projeto Firebase; mantenha-o só na sua máquina e em ambientes seguros.
