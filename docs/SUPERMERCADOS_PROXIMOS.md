# Supermercados próximos / Promoções perto de você

## Como funciona

1. **Com cidade no perfil**: Mostra supermercados da cidade do usuário.
2. **Com GPS**: Mostra supermercados num raio de 1–20 km; se nenhum no raio, usa lista por cidade.
3. **Prioridade**: Mercados onde o usuário já registrou preços aparecem primeiro.
4. **Fallback**: Se o endpoint autenticado falhar, usa lista pública por cidade.

## O que precisa funcionar

- **Cidade definida**: Usuário deve ter cidade no perfil (cadastro ou editar em Perfil).
- **Supermercados com lat/lng**: Para busca por GPS, lojas precisam ter coordenadas.
- **Backend rodando**: API acessível (localhost ou servidor).
- **Dados no banco**: Rodar `python -m scripts.seed_mock --create-user` para popular.

## Verificação rápida

1. Backend: `http://localhost:8000/health`
2. Seed: `cd backend && python -m scripts.seed_mock --create-user`
3. App: Login, ir em Perfil → Editar cidade → "São Paulo"
4. Home: Seção "Promoções perto de você" deve listar os supermercados.
