from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from sqlalchemy import func, desc
from typing import List
from datetime import datetime, timedelta
from uuid import uuid4

from ...database import get_db
from ...schemas.price import PriceCreate, PriceResponse
from ...models.price import Price
from ...models.supermarket import Supermarket
from ...models.store_activity import StoreActivity
from ..deps import get_current_user_id

router = APIRouter(prefix="/prices")


@router.post("/", response_model=PriceResponse, status_code=status.HTTP_201_CREATED)
async def create_price(
    price_data: PriceCreate,
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db)
):
    """Submit a new price with intelligent validation to prevent sabotage"""
    # Buscar preços recentes do mesmo produto/mercado (últimos 30 dias)
    start_date = datetime.utcnow() - timedelta(days=30)
    recent_prices = db.query(Price).join(Supermarket).filter(
        Price.product_id == price_data.product_id,
        Supermarket.id == price_data.supermarket_id,
        Price.date >= start_date,
        Price.is_suspicious == False,  # Ignorar preços suspeitos no cálculo
        Price.needs_review == False,    # Ignorar preços pendentes
    ).all()
    
    is_suspicious = False
    needs_review = False
    
    if recent_prices:
        # Calcular média e desvio padrão apenas de preços confirmados
        prices_list = [p.price for p in recent_prices]
        avg_price = sum(prices_list) / len(prices_list)
        
        # Calcular desvio padrão
        variance = sum((p - avg_price) ** 2 for p in prices_list) / len(prices_list)
        std_dev = variance ** 0.5
        
        # Verificar se preço está muito fora do padrão
        diff_percent = abs(price_data.price - avg_price) / avg_price if avg_price > 0 else 0
        
        # Marcar como suspeito se:
        # 1. Diferença > 30% da média OU
        # 2. Diferença > 2 desvios padrão
        if diff_percent > 0.30 or (std_dev > 0 and abs(price_data.price - avg_price) > 2 * std_dev):
            is_suspicious = True
            needs_review = True
    
    new_price = Price(
        id=str(uuid4()),
        product_id=price_data.product_id,
        supermarket_id=price_data.supermarket_id,
        user_id=user_id,
        price=price_data.price,
        is_suspicious=is_suspicious,
        needs_review=needs_review,
        confirmed_count=0 if is_suspicious else 1,  # Se não suspeito, já conta como 1 confirmação
        rejected_count=0
    )

    db.add(new_price)
    db.commit()
    db.refresh(new_price)

    # Criar registro de atividade na loja
    activity = StoreActivity(
        id=str(uuid4()),
        store_id=price_data.supermarket_id,
        product_id=price_data.product_id,
        price_id=new_price.id,
        user_id=user_id,
        price=price_data.price,
    )
    db.add(activity)
    
    # Atualizar métricas do supermercado
    supermarket = db.query(Supermarket).filter(
        Supermarket.id == price_data.supermarket_id
    ).first()
    if supermarket:
        supermarket.last_activity_at = datetime.utcnow()
        supermarket.total_prices_count = db.query(Price).filter(
            Price.supermarket_id == price_data.supermarket_id,
            Price.is_suspicious == False
        ).count()
    
    db.commit()

    return new_price


@router.get("/product/{product_id}/history", response_model=List[PriceResponse])
async def get_price_history(
    product_id: str,
    city: str = Query(...),
    days: int = Query(30, ge=1, le=365),
    db: Session = Depends(get_db)
):
    """Get price history for a product in a specific city"""
    start_date = datetime.utcnow() - timedelta(days=days)

    prices = db.query(Price).join(Supermarket).filter(
        Price.product_id == product_id,
        Price.date >= start_date,
        Supermarket.city == city
    ).order_by(desc(Price.date)).all()

    return prices


@router.get("/product/{product_id}/compare")
async def compare_prices(
    product_id: str,
    city: str = Query(...),
    db: Session = Depends(get_db)
):
    """Compare latest prices across supermarkets"""
    # Subquery to get latest price per supermarket
    subquery = db.query(
        Price.supermarket_id,
        func.max(Price.date).label('max_date')
    ).filter(
        Price.product_id == product_id
    ).group_by(Price.supermarket_id).subquery()

    # Get prices with supermarket info
    prices = db.query(
        Price,
        Supermarket
    ).join(
        subquery,
        (Price.supermarket_id == subquery.c.supermarket_id) &
        (Price.date == subquery.c.max_date)
    ).join(
        Supermarket,
        Price.supermarket_id == Supermarket.id
    ).filter(
        Supermarket.city == city
    ).all()

    result = []
    for price, supermarket in prices:
        result.append({
            "supermarket": {
                "id": supermarket.id,
                "name": supermarket.name,
                "city": supermarket.city
            },
            "price": price.price,
            "date": price.date
        })

    return result


@router.get("/product/{product_id}/lowest")
async def get_lowest_price(
    product_id: str,
    city: str = Query(...),
    days: int = Query(7, ge=1, le=30),
    db: Session = Depends(get_db)
):
    """Get lowest price for a product in the last N days"""
    start_date = datetime.utcnow() - timedelta(days=days)

    lowest_price = db.query(
        Price,
        Supermarket
    ).join(
        Supermarket
    ).filter(
        Price.product_id == product_id,
        Price.date >= start_date,
        Supermarket.city == city
    ).order_by(Price.price.asc()).first()

    if not lowest_price:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="No prices found"
        )

    price, supermarket = lowest_price

    return {
        "price": price.price,
        "date": price.date,
        "supermarket": {
            "id": supermarket.id,
            "name": supermarket.name,
            "city": supermarket.city
        }
    }
