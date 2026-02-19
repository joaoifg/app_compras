#!/usr/bin/env python3
"""
Seed de dados mock para joao.dias@cfo.org.br.

Uso:
  cd backend
  python -m scripts.seed_mock

Ou com criação de usuário (se não existir):
  python -m scripts.seed_mock --create-user

Requer:
- DATABASE_URL no .env (usa localhost automaticamente se host for "postgres" e rodar fora do Docker)
- Usuário joao.dias@cfo.org.br exista no banco (via login no app)
- Use --create-user para criar o usuário localmente para testes
"""
import sys
import os
import random
from datetime import datetime, timedelta, timezone
from uuid import uuid4

# Garante que o backend está no path
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

# Carrega .env manualmente para ajustar DATABASE_URL antes do app
_env_path = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), ".env")
if os.path.isfile(_env_path):
    with open(_env_path) as f:
        for line in f:
            line = line.strip()
            if line.startswith("DATABASE_URL=") and not line.startswith("#"):
                _url = line.split("=", 1)[1].strip().strip('"').strip("'")
                if "@postgres:" in _url or "@postgres/" in _url:
                    _url = _url.replace("@postgres:", "@localhost:").replace("@postgres/", "@localhost/")
                    os.environ["DATABASE_URL"] = _url
                break

from sqlalchemy.orm import Session
from app.database import SessionLocal
from app.models.user import User
from app.models.supermarket import Supermarket
from app.models.product import Product
from app.models.price import Price
from app.models.store_activity import StoreActivity
from app.models.shopping_list import ShoppingList, shopping_list_items


EMAIL = "joao.dias@cfo.org.br"

# Supermercados por cidade (chave = nome da cidade)
SUPERMARKETS_BY_CITY = {
    "São Paulo": [
    {"name": "Atacadão Pinheiros", "address": "R. dos Pinheiros 500", "lat": -23.5615, "lng": -46.6888},
    {"name": "Carrefour Vergueiro", "address": "Av. Vergueiro 2000", "lat": -23.5765, "lng": -46.6334},
    {"name": "Extra Paulista", "address": "Av. Paulista 1500", "lat": -23.5612, "lng": -46.6585},
    {"name": "Pão de Açúcar Moema", "address": "Av. Ibirapuera 3000", "lat": -23.5987, "lng": -46.6634},
    {"name": "Bretas Centro", "address": "R. Augusta 150", "lat": -23.5505, "lng": -46.6333},
    {"name": "CompreBem Vila Madalena", "address": "R. Harmonia 400", "lat": -23.5502, "lng": -46.6891},
    {"name": "Bompreço Itaim", "address": "R. Joaquim Floriano 500", "lat": -23.5789, "lng": -46.6798},
    {"name": "Dia Supermercado", "address": "R. Consolação 1800", "lat": -23.5510, "lng": -46.6580},
    {"name": "Condor Perdizes", "address": "R. Cardeal Arcoverde 2000", "lat": -23.5321, "lng": -46.6812},
    {"name": "OBA Hortifruti", "address": "Al. Santos 2100", "lat": -23.5645, "lng": -46.6543},
    {"name": "Sonda Super Vila Olímpia", "address": "R. Olimpíadas 200", "lat": -23.5920, "lng": -46.6860},
    {"name": "Carrefour Market Moema", "address": "Av. dos Bandeirantes 1000", "lat": -23.6010, "lng": -46.6550},
    {"name": "Supermercado Zona Sul", "address": "Av. Washington Luís 3000", "lat": -23.6050, "lng": -46.6400},
    {"name": "Mercado Municipal Brás", "address": "R. da Cantareira 306", "lat": -23.5430, "lng": -46.6150},
    {"name": "Super Giassi Aclimação", "address": "R. Vergueiro 2000", "lat": -23.5580, "lng": -46.6350},
    {"name": "Hortifruti Natural da Terra", "address": "Al. Santos 1000", "lat": -23.5620, "lng": -46.6520},
    {"name": "Supermercado Dona Deusa", "address": "R. Oscar Freire 500", "lat": -23.5550, "lng": -46.6680},
    {"name": "Atacadão Zona Leste", "address": "Av. Radial Leste 5000", "lat": -23.5350, "lng": -46.5700},
    {"name": "Extra Iguatemi", "address": "Av. Brigadeiro Faria Lima 2232", "lat": -23.5850, "lng": -46.6820},
    {"name": "Prezunic Copacabana SP", "address": "R. dos Pinheiros 800", "lat": -23.5580, "lng": -46.6920},
    {"name": "Casa Santa Luzia", "address": "Al. Lorena 1471", "lat": -23.5680, "lng": -46.6640},
    {"name": "St. Marche JK", "address": "Av. Juscelino Kubitschek 500", "lat": -23.5920, "lng": -46.6900},
    {"name": "Supermercado Drogasil", "address": "R. Augusta 2500", "lat": -23.5620, "lng": -46.6620},
    {"name": "Supermercado Tauste", "address": "Av. Rebouças 3000", "lat": -23.5650, "lng": -46.7050},
    {"name": "Empório São Paulo", "address": "R. Bela Cintra 2000", "lat": -23.5520, "lng": -46.6680},
    ],
    # Cidade Ocidental (GO) - mercados da região
    "Cidade Ocidental": [
        {"name": "Primavera Supermercado", "address": "Av. Central 500", "lat": -16.0600, "lng": -47.9200},
        {"name": "Mercado Cristal", "address": "R. das Flores 200", "lat": -16.1900, "lng": -47.8500},
        {"name": "Super Rios", "address": "Av. Brasil 1000", "lat": -16.2000, "lng": -47.9200},
        {"name": "Rio Verde", "address": "R. Goiás 300", "lat": -16.2100, "lng": -47.9100},
        {"name": "Atacadão Cidade Ocidental", "address": "BR-040 km 25", "lat": -16.0750, "lng": -47.9300},
        {"name": "Supermercado Bom Preço", "address": "Av. Principal 150", "lat": -16.0680, "lng": -47.9180},
        {"name": "Mercado Popular", "address": "R. Nova 80", "lat": -16.0550, "lng": -47.9350},
        {"name": "Dia Supermercado Ocidental", "address": "Av. Comercial 400", "lat": -16.0850, "lng": -47.9150},
    ],
}

# Fallback para cidades não mapeadas (usa São Paulo)
DEFAULT_SUPERMARKETS = SUPERMARKETS_BY_CITY["São Paulo"]

# Produtos mock (~100 itens variados)
PRODUCTS = [
    # Alimentos básicos
    ("Arroz Tio João 5kg", "7891234567890", "Alimentos", "Tio João"),
    ("Feijão Carioca 1kg", "7891234567891", "Alimentos", "Camil"),
    ("Óleo de Soja 900ml", "7891234567892", "Alimentos", "Soya"),
    ("Açúcar 1kg", "7891234567893", "Alimentos", "União"),
    ("Café Pilão 500g", "7891234567894", "Alimentos", "Pilão"),
    ("Macarrão Espaguete 500g", "7891234567803", "Alimentos", "Barilla"),
    ("Molho de Tomate 340g", "7891234567804", "Alimentos", "Pomarola"),
    ("Biscoito Recheado 140g", "7891234567814", "Alimentos", "Oreo"),
    ("Chocolate ao Leite 90g", "7891234567815", "Alimentos", "Garoto"),
    ("Bolacha Água e Sal 140g", "7891234567816", "Alimentos", "Vitarella"),
    ("Arroz Integral 1kg", "7891234567820", "Alimentos", "Tio João"),
    ("Feijão Preto 1kg", "7891234567821", "Alimentos", "Camil"),
    ("Farinha de Trigo 1kg", "7891234567822", "Alimentos", "Dona Benta"),
    ("Sal Refinado 1kg", "7891234567823", "Alimentos", "Cisne"),
    ("Café Melitta 250g", "7891234567824", "Alimentos", "Melitta"),
    ("Achocolatado 400g", "7891234567825", "Alimentos", "Nescau"),
    ("Leite em Pó 400g", "7891234567826", "Alimentos", "Ninho"),
    ("Sardinha em Lata 125g", "7891234567827", "Alimentos", "Gomes da Costa"),
    ("Atum em Lata 170g", "7891234567828", "Alimentos", "Coqueiro"),
    ("Milho em Conserva 200g", "7891234567829", "Alimentos", "Quero"),
    ("Ervilha em Lata 200g", "7891234567830", "Alimentos", "Quero"),
    ("Maionese 500g", "7891234567831", "Alimentos", "Hellmann's"),
    ("Ketchup 397g", "7891234567832", "Alimentos", "Heinz"),
    ("Mostarda 255g", "7891234567833", "Alimentos", "Heinz"),
    ("Granola 400g", "7891234567834", "Alimentos", "Nestlé"),
    ("Aveia em Flocos 400g", "7891234567835", "Alimentos", "Quaker"),
    ("Miojo Galinha 85g", "7891234567836", "Alimentos", "Nissin"),
    ("Pão de Forma 500g", "7891234567837", "Alimentos", "Pullman"),
    ("Bisnaguinha 300g", "7891234567838", "Alimentos", "Pullman"),
    ("Tapioca 500g", "7891234567839", "Alimentos", "Yoki"),
    ("Creme de Leite 200g", "7891234567840", "Alimentos", "Nestlé"),
    # Laticínios e Frios
    ("Leite Integral 1L", "7891234567895", "Laticínios", "Parmalat"),
    ("Manteiga 200g", "7891234567896", "Laticínios", "Qualy"),
    ("Queijo Mussarela 300g", "7891234567897", "Laticínios", "Sadia"),
    ("Iogurte Natural 170g", "7891234567898", "Laticínios", "Danone"),
    ("Ovos 12 unidades", "7891234567899", "Frios", "Fazenda Santa Rita"),
    ("Presunto 100g", "7891234567802", "Frios", "Sadia"),
    ("Leite Desnatado 1L", "7891234567841", "Laticínios", "Parmalat"),
    ("Requeijão 200g", "7891234567842", "Laticínios", "Catupiry"),
    ("Queijo Prato 200g", "7891234567843", "Laticínios", "Tirolez"),
    ("Queijo Cottage 150g", "7891234567844", "Laticínios", "Vigor"),
    ("Ricota 200g", "7891234567845", "Laticínios", "Sadia"),
    ("Mortadela 100g", "7891234567846", "Frios", "Seara"),
    ("Salame 100g", "7891234567847", "Frios", "Sadia"),
    ("Peito de Peru 100g", "7891234567848", "Frios", "Sadia"),
    # Carnes
    ("Frango Congelado 1kg", "7891234567800", "Carnes", "Sadia"),
    ("Carne Bovina 1kg", "7891234567801", "Carnes", None),
    ("Linguiça Toscana 500g", "7891234567849", "Carnes", "Seara"),
    ("Carne Moída 500g", "7891234567850", "Carnes", None),
    ("Bacon 200g", "7891234567851", "Carnes", "Sadia"),
    ("Costela Bovina 1kg", "7891234567852", "Carnes", None),
    # Bebidas
    ("Refrigerante Cola 2L", "7891234567810", "Bebidas", "Coca-Cola"),
    ("Suco de Laranja 1L", "7891234567811", "Bebidas", "Del Valle"),
    ("Água Mineral 1,5L", "7891234567812", "Bebidas", "Crystal"),
    ("Cerveja 6 unidades", "7891234567813", "Bebidas", "Brahma"),
    ("Refrigerante Guaraná 2L", "7891234567853", "Bebidas", "Antarctica"),
    ("Suco de Uva 1L", "7891234567854", "Bebidas", "Del Valle"),
    ("Água Tônica 1L", "7891234567855", "Bebidas", "Schweppes"),
    ("Energético 250ml", "7891234567856", "Bebidas", "Red Bull"),
    ("Vinho Tinto 750ml", "7891234567857", "Bebidas", "Gato Negro"),
    ("Vinho Branco 750ml", "7891234567858", "Bebidas", "Gato Negro"),
    ("Chá Gelado 1,5L", "7891234567859", "Bebidas", "Lipton"),
    ("Água de Coco 1L", "7891234567860", "Bebidas", "Kero Coco"),
    ("Café Solúvel 50g", "7891234567861", "Bebidas", "Nescafé"),
    ("Achocolatado 200ml", "7891234567862", "Bebidas", "Toddy"),
    # Higiene e limpeza
    ("Sabonete Líquido 250ml", "7891234567805", "Higiene", "Dove"),
    ("Detergente 500ml", "7891234567806", "Limpeza", "Ypê"),
    ("Papel Higiênico 12 rolos", "7891234567807", "Higiene", "Neve"),
    ("Shampoo 400ml", "7891234567808", "Higiene", "Head & Shoulders"),
    ("Creme Dental 90g", "7891234567809", "Higiene", "Colgate"),
    ("Sabão em Pó 1kg", "7891234567817", "Limpeza", "Omo"),
    ("Amaciante 2L", "7891234567818", "Limpeza", "Comfort"),
    ("Desinfetante 500ml", "7891234567819", "Limpeza", "Pinho Sol"),
    ("Sabonete em Barra 90g", "7891234567863", "Higiene", "Protex"),
    ("Condicionador 400ml", "7891234567864", "Higiene", "Seda"),
    ("Desodorante 150ml", "7891234567865", "Higiene", "Rexona"),
    ("Escova de Dentes", "7891234567866", "Higiene", "Colgate"),
    ("Fio Dental 50m", "7891234567867", "Higiene", "Johnson"),
    ("Álcool 70% 500ml", "7891234567868", "Limpeza", "Ypê"),
    ("Esponja de Aço", "7891234567869", "Limpeza", "Bombril"),
    ("Lustra Móveis 500ml", "7891234567870", "Limpeza", "Brilux"),
    ("Alvejante 2L", "7891234567871", "Limpeza", "Qboa"),
    # Pet e outros
    ("Ração Cães Adulto 15kg", "7891234567872", "Pet", "Pedigree"),
    ("Ração Gatos 1kg", "7891234567873", "Pet", "Whiskas"),
    ("Sachê Pet 85g", "7891234567874", "Pet", "Friskies"),
    ("Chá de Bebê 100 un", "7891234567875", "Bebê", "Huggies"),
    ("Fralda Descartável P 44un", "7891234567876", "Bebê", "Pampers"),
    ("Lenço Umedecido 80un", "7891234567877", "Bebê", "Johnson"),
]


def ensure_user(db: Session, create_if_missing: bool, city: str):
    user = db.query(User).filter(User.email == EMAIL).first()
    if user:
        if city and user.city != city:
            user.city = city
            db.commit()
            db.refresh(user)
        return user
    if not create_if_missing:
        return None
    user = User(
        id="seed-joao-dias",
        email=EMAIL,
        name="João Dias",
        city=city or "São Paulo",
    )
    db.add(user)
    db.commit()
    db.refresh(user)
    return user


def create_supermarkets(db: Session, city: str) -> list[Supermarket]:
    supermarkets = SUPERMARKETS_BY_CITY.get(city) or DEFAULT_SUPERMARKETS
    created = []
    for s in supermarkets:
        existing = db.query(Supermarket).filter(
            Supermarket.name == s["name"],
            Supermarket.city == city,
        ).first()
        if existing:
            created.append(existing)
            continue
        state = "GO" if city == "Cidade Ocidental" else "SP"
        sup = Supermarket(
            id=str(uuid4()),
            name=s["name"],
            city=city,
            state=state,
            address=s["address"],
            latitude=s["lat"],
            longitude=s["lng"],
            place_id=f"mock_{s['name'].replace(' ', '_')}",
            rating=round(random.uniform(4.0, 4.8), 1),
            user_ratings_total=random.randint(100, 2000),
        )
        db.add(sup)
        created.append(sup)
    db.commit()
    for s in created:
        db.refresh(s)
    return created


def create_products(db: Session) -> list[Product]:
    created = []
    for name, barcode, category, brand in PRODUCTS:
        existing = db.query(Product).filter(Product.barcode == barcode).first()
        if existing:
            created.append(existing)
            continue
        prod = Product(
            id=str(uuid4()),
            name=name,
            barcode=barcode,
            category=category,
            brand=brand,
        )
        db.add(prod)
        created.append(prod)
    db.commit()
    for p in created:
        db.refresh(p)
    return created


def _random_recent_date() -> datetime:
    """Retorna data aleatória favorecendo períodos recentes (6h, 24h, 3 dias)."""
    r = random.random()
    now = datetime.now(timezone.utc).replace(tzinfo=None)
    if r < 0.15:  # 15% nas últimas 6h
        return now - timedelta(hours=random.randint(0, 6))
    if r < 0.35:  # 20% nas últimas 24h
        return now - timedelta(hours=random.randint(6, 24))
    if r < 0.55:  # 20% nos últimos 3 dias
        return now - timedelta(days=random.randint(1, 3))
    if r < 0.80:  # 25% na última semana
        return now - timedelta(days=random.randint(3, 7))
    # 20% entre 1-6 semanas
    return now - timedelta(days=random.randint(7, 45))


def create_prices_and_activity(
    db: Session,
    user_id: str,
    supermarkets: list[Supermarket],
    products: list[Product],
) -> None:
    """Cria centenas de preços do usuário em vários supermercados (para 'onde você compra' e promoções)."""
    # Usuário compra muito em 8 supermercados principais
    main_stores = random.sample(supermarkets, min(8, len(supermarkets)))
    other_stores = [s for s in supermarkets if s not in main_stores]

    for prod in products:
        base_price = random.uniform(2.0, 45.0)  # Base por produto para variar pouco entre lojas

        # Em cada supermercado principal: vários preços (2-6 registros)
        for store in main_stores:
            for _ in range(random.randint(2, 6)):
                price_val = round(base_price * (1 + random.uniform(-0.12, 0.18)), 2)
                dt = _random_recent_date()
                price_id = str(uuid4())
                price_rec = Price(
                    id=price_id,
                    product_id=prod.id,
                    supermarket_id=store.id,
                    user_id=user_id,
                    price=price_val,
                    date=dt,
                )
                db.add(price_rec)
                db.flush()
                act = StoreActivity(
                    id=str(uuid4()),
                    store_id=store.id,
                    product_id=prod.id,
                    price_id=price_id,
                    user_id=user_id,
                    price=price_val,
                    created_at=dt,
                )
                db.add(act)

        # Em outros supermercados: poucos preços cada (até 10 lojas)
        for store in random.sample(other_stores, min(10, len(other_stores))):
            for _ in range(random.randint(1, 2)):
                price_val = round(base_price * (1 + random.uniform(-0.1, 0.2)), 2)
                dt = _random_recent_date()
                price_id = str(uuid4())
                price_rec = Price(
                    id=price_id,
                    product_id=prod.id,
                    supermarket_id=store.id,
                    user_id=user_id,
                    price=price_val,
                    date=dt,
                )
                db.add(price_rec)
                db.flush()
                act = StoreActivity(
                    id=str(uuid4()),
                    store_id=store.id,
                    product_id=prod.id,
                    price_id=price_id,
                    user_id=user_id,
                    price=price_val,
                    created_at=dt,
                )
                db.add(act)

    db.commit()


def update_supermarket_metrics(db: Session) -> None:
    """Atualiza average_savings e total_prices_count dos supermercados."""
    from sqlalchemy import func
    for sup in db.query(Supermarket).all():
        stats = (
            db.query(func.avg(Price.price).label("avg"), func.count(Price.id).label("cnt"))
            .filter(Price.supermarket_id == sup.id)
            .first()
        )
        if stats and stats.cnt > 0:
            sup.average_savings = round(stats.avg or 0, 2)
            sup.total_prices_count = stats.cnt
            last = (
                db.query(Price.date)
                .filter(Price.supermarket_id == sup.id)
                .order_by(Price.date.desc())
                .first()
            )
            if last:
                sup.last_activity_at = last[0]
    db.commit()


def create_shopping_lists(db: Session, user_id: str, products: list[Product]) -> None:
    lists_data = [
        "Compras do mês",
        "Feira semanal",
        "Churrasco",
        "Despensa",
        "Limpeza",
        "Café da manhã",
        "Almoço família",
        "Pet shop",
        "Higiene pessoal",
        "Bebidas festa",
        "Fim de semana",
        "Dieta low carb",
    ]
    for name in lists_data:
        sl = ShoppingList(
            id=str(uuid4()),
            user_id=user_id,
            name=name,
        )
        db.add(sl)
        db.flush()
        # Adiciona itens (5–18 por lista)
        n_items = random.randint(5, 18)
        for prod in random.sample(products, min(n_items, len(products))):
            db.execute(
                shopping_list_items.insert().values(
                    id=str(uuid4()),
                    shopping_list_id=sl.id,
                    product_id=prod.id,
                    quantity=float(random.randint(1, 4)),
                    is_checked=random.choice([True, False]),
                    price=round(random.uniform(2.0, 45.0), 2) if random.random() > 0.4 else None,
                )
            )
    db.commit()


def _calculate_level(points: int) -> int:
    if points < 100:
        return 1
    elif points < 300:
        return 2
    elif points < 600:
        return 3
    elif points < 1000:
        return 4
    elif points < 2000:
        return 5
    elif points < 5000:
        return 6
    elif points < 10000:
        return 7
    else:
        return 8 + (points - 10000) // 5000


def ensure_user_score(db: Session, user_id: str, prices_count: int, lists_count: int) -> None:
    """Cria ou atualiza UserScore com pontuação alta para o usuário mock."""
    from app.models.user_score import UserScore

    score = db.query(UserScore).filter(UserScore.user_id == user_id).first()
    # ~2 pontos por preço + bônus por lista
    total_pts = prices_count * 2 + lists_count * 10 + random.randint(200, 500)
    if score:
        score.total_points = total_pts
        score.level = _calculate_level(total_pts)
        score.prices_submitted = prices_count
        score.lists_created = lists_count
        score.products_added = min(50, prices_count // 2)  # estimativa
    else:
        score = UserScore(
            id=str(uuid4()),
            user_id=user_id,
            total_points=total_pts,
            level=_calculate_level(total_pts),
            prices_submitted=prices_count,
            products_added=min(50, prices_count // 2),
            lists_created=lists_count,
        )
        db.add(score)
    db.commit()


def main():
    import argparse
    parser = argparse.ArgumentParser(description="Seed mock para joao.dias@cfo.org.br")
    parser.add_argument("--create-user", action="store_true", help="Criar usuário se não existir")
    parser.add_argument("--city", default="Cidade Ocidental", help="Cidade para os dados mock (ex: Cidade Ocidental, São Paulo)")
    args = parser.parse_args()

    city = args.city.strip() if args.city else "Cidade Ocidental"

    db = SessionLocal()
    try:
        user = ensure_user(db, args.create_user, city)
        if not user:
            print(f"Usuário {EMAIL} não encontrado.")
            print("Faça login no app com esse email primeiro, ou use --create-user para criar localmente.")
            sys.exit(1)

        print(f"Usando usuário: {user.name} ({user.email}) - cidade: {city}")

        print("Criando supermercados...")
        supermarkets = create_supermarkets(db, city)
        print(f"  {len(supermarkets)} supermercados")

        print("Criando produtos...")
        products = create_products(db)
        print(f"  {len(products)} produtos")

        print("Criando preços e atividades...")
        create_prices_and_activity(db, user.id, supermarkets, products)
        prices_count = db.query(Price).filter(Price.user_id == user.id).count()
        print(f"  {prices_count} preços criados")

        print("Atualizando métricas dos supermercados...")
        update_supermarket_metrics(db)
        print("  OK")

        print("Criando listas de compras...")
        create_shopping_lists(db, user.id, products)
        lists_count = db.query(ShoppingList).filter(ShoppingList.user_id == user.id).count()
        print(f"  {lists_count} listas criadas")

        print("Atualizando pontuação do usuário...")
        ensure_user_score(db, user.id, prices_count, lists_count)
        print("  OK")

        print("\nSeed concluído com sucesso para joao.dias@cfo.org.br")
    finally:
        db.close()


if __name__ == "__main__":
    main()
