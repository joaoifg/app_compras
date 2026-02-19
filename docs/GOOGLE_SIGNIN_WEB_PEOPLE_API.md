# Ativar People API para Login com Google (Web)

## Erro que você viu

```
People API has not been used in project 1071030284537 before or it is disabled.
Enable it by visiting https://console.developers.google.com/apis/api/people.googleapis.com/overview?project=1071030284537
```

## O que fazer (rápido)

1. **Abra este link** (projeto já selecionado):
   - https://console.developers.google.com/apis/api/people.googleapis.com/overview?project=1071030284537

2. **Clique em "ATIVAR"** (ou "Enable").

3. **Aguarde 1–2 minutos** e tente de novo o "Continuar com Google" no app.

---

## Se o link não abrir

1. Acesse: https://console.cloud.google.com  
2. Selecione o projeto **appcompras** (ou o que está vinculado ao Firebase).  
3. No menu (☰), vá em **APIs e serviços** → **Biblioteca**.  
4. Pesquise por **People API**.  
5. Clique em **People API** → **ATIVAR**.

---

## Sobre o aviso no console (COOP)

As mensagens **"Cross-Origin-Opener-Policy policy would block the window.closed call"** aparecem por causa do popup do Google. Foi adicionada a meta tag no `web/index.html`:

```html
<meta http-equiv="Cross-Origin-Opener-Policy" content="same-origin-allow-popups">
```

Isso deve reduzir o problema. Depois de ativar a People API, o login com Google na web deve concluir (o token já estava sendo recebido; o 403 era por causa da API desativada).
