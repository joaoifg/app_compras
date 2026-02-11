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
from ..deps import get_current_user_id

router = APIRouter(prefix="/prices")


@router.post("/", response_model=PriceResponse, status_code=status.HTTP_201_CREATED)
async def create_price(
    price_data: PriceCreate,
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db)
):
    """Submit a new price"""
    new_price = Price(
        id=str(uuid4()),
        product_id=price_data.product_id,
        supermarket_id=price_data.supermarket_id,
        user_id=user_id,
        price=price_data.price
    )

    db.add(new_price)
    db.commit()
    db.refresh(new_price)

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
