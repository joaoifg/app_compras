# Seed de dados mock (joao.dias@cfo.org.br)

Script para popular o banco com muitos dados de exemplo para a conta `joao.dias@cfo.org.br`.

## Cidade

Por padrão usa **Cidade Ocidental** (GO). Para São Paulo:

```bash
python -m scripts.seed_mock --city "São Paulo"
```

## O que é criado

- **25 supermercados** em São Paulo (com lat/lng para "próximos" funcionar)
- **~88 produtos** (alimentos, laticínios, carnes, bebidas, higiene, limpeza, pet, bebê)
- **Milhares de preços** do usuário em vários supermercados (para "Onde você compra" e promoções)
- **12 listas de compras** com itens
- **UserScore** com pontuação alta (nível, pontos, badges)

## Como rodar

### 1. Banco de dados

O backend precisa conseguir conectar ao banco:

- **Com Docker:** `docker-compose up -d` na pasta `backend`
- **Sem Docker:** use `DATABASE_URL` com `localhost` no `.env` (veja [BACKEND_SEM_DOCKER.md](BACKEND_SEM_DOCKER.md))

### 2. Executar o seed

```bash
cd backend
python -m scripts.seed_mock
```

Se o usuário `joao.dias@cfo.org.br` ainda não existir:

```bash
python -m scripts.seed_mock --create-user
```

O `--create-user` cria o usuário com id `seed-joao-dias` no banco. Para o app funcionar com login, o usuário precisa existir no Firebase; para testes locais com o usuário criado pelo seed, use autenticação mock ou ajuste o backend.

### 3. Login no app

Para o fluxo normal (Firebase):

1. Crie/use a conta `joao.dias@cfo.org.br` no Firebase
2. Faça login no app
3. Depois rode o seed (sem `--create-user`) – o script encontra o usuário pelo email e associa os dados
