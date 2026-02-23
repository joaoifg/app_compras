from fastapi import APIRouter, Depends, HTTPException, Query, Request, status
from sqlalchemy.orm import Session
from sqlalchemy import func, desc
from typing import List
from datetime import datetime, timedelta
from uuid import uuid4
import unicodedata

from ...database import get_db
from ...schemas.price import PriceCreate, PriceResponse, PriceVoteResponse, SOURCE_CONFIDENCE
from ...models.price import Price
from ...models.price_vote import PriceVote
from ...models.supermarket import Supermarket
from ...models.store_activity import StoreActivity
from ...models.user_score import UserScore
from ..deps import get_current_user_id
from ...constants.adjacent_cities import get_cities_with_adjacent
from ...rate_limit import limiter

router = APIRouter(prefix="/prices")


def _normalize_city(city: str) -> str:
    """Normaliza cidade para comparação (lowercase, sem acentos, trim)."""
    if not city:
        return ""
    s = unicodedata.normalize("NFD", city.lower().strip())
    s = "".join(c for c in s if unicodedata.category(c) != "Mn")
    return s


def _get_store_ids_for_city(db: Session, city: str) -> list[str]:
    """Retorna IDs de supermercados na cidade + adjacentes."""
    cities_expanded = get_cities_with_adjacent(city)
    norm_set = {_normalize_city(c) for c in cities_expanded}
    all_stores = db.query(Supermarket).all()
    return [s.id for s in all_stores if _normalize_city(s.city) in norm_set]


def _compute_freshness(date: datetime) -> str:
    """Compute freshness label for a price date."""
    age = datetime.utcnow() - date
    if age <= timedelta(hours=24):
        return "fresh"
    elif age <= timedelta(days=3):
        return "recent"
    elif age <= timedelta(days=7):
        return "aging"
    else:
        return "stale"


def _add_points(db: Session, user_id: str, points: int) -> None:
    """Add points to a user's score (gamification)."""
    score = db.query(UserScore).filter(UserScore.user_id == user_id).first()
    if score:
        score.total_points += points
        score.updated_at = datetime.utcnow()
    else:
        score = UserScore(
            id=str(uuid4()),
            user_id=user_id,
            total_points=points,
            level=1,
            prices_submitted=0,
            products_added=0,
            lists_created=0,
        )
        db.add(score)


def _cross_validate(db: Session, new_price: Price) -> None:
    """
    Cross-validation: compare manual prices against recent NFC-e prices
    for the same product + same supermarket.
    """
    if new_price.source == "nfc_e":
        return  # NFC-e is the reference, no need to validate

    start_date = datetime.utcnow() - timedelta(days=7)
    nfc_price = db.query(Price).filter(
        Price.product_id == new_price.product_id,
        Price.supermarket_id == new_price.supermarket_id,
        Price.source == "nfc_e",
        Price.date >= start_date,
        Price.is_suspicious == False,
    ).order_by(desc(Price.date)).first()

    if not nfc_price:
        return

    if nfc_price.price <= 0:
        return

    diff_pct = abs(new_price.price - nfc_price.price) / nfc_price.price

    if diff_pct > 0.20:
        # >20% divergence from NFC-e → suspicious
        new_price.is_suspicious = True
        new_price.needs_review = True
    elif diff_pct <= 0.05:
        # ≤5% of NFC-e → boost confidence (confirmed by receipt)
        new_price.confidence_score = max(new_price.confidence_score, 75)


@router.post("/", response_model=PriceResponse, status_code=status.HTTP_201_CREATED)
@limiter.limit("30/minute")
async def create_price(
    request: Request,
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

    # Definir confidence_score baseado na fonte
    confidence_score = SOURCE_CONFIDENCE.get(price_data.source.value, 50)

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
        # Exceto: preços de NFC-e nunca são suspeitos
        if price_data.source.value != "nfc_e":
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
        rejected_count=0,
        source=price_data.source.value,
        confidence_score=confidence_score,
        source_ref=price_data.source_ref,
    )

    # Cross-validation against NFC-e
    _cross_validate(db, new_price)

    try:
        db.add(new_price)
        db.flush()  # Flush to get new_price.id without committing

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
        db.refresh(new_price)
    except Exception:
        db.rollback()
        raise

    return new_price


@router.post("/{price_id}/confirm", response_model=PriceVoteResponse)
@limiter.limit("20/minute")
async def confirm_price(
    request: Request,
    price_id: str,
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db)
):
    """Confirm a price (community validation). Author cannot vote on own price."""
    price = db.query(Price).filter(Price.id == price_id).first()
    if not price:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Price not found"
        )

    # Author cannot vote on own price
    if price.user_id == user_id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Você não pode votar no próprio preço"
        )

    # Check if user already voted on this price
    existing_vote = db.query(PriceVote).filter(
        PriceVote.price_id == price_id,
        PriceVote.user_id == user_id,
    ).first()
    if existing_vote:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Você já votou neste preço"
        )

    # Create vote
    vote = PriceVote(
        id=str(uuid4()),
        price_id=price_id,
        user_id=user_id,
        vote="confirm",
    )
    db.add(vote)

    # Update price counters
    price.confirmed_count += 1
    price.confidence_score = min(price.confidence_score + 5, 100)

    # If confirmed_count >= 3 → validated by community
    if price.confirmed_count >= 3:
        price.is_suspicious = False
        price.needs_review = False

    # Gamification: +2 points to voter, +5 to price author
    _add_points(db, user_id, 2)
    _add_points(db, price.user_id, 5)

    db.commit()
    db.refresh(vote)
    db.refresh(price)

    return PriceVoteResponse(
        id=vote.id,
        price_id=vote.price_id,
        user_id=vote.user_id,
        vote=vote.vote,
        created_at=vote.created_at,
        confirmed_count=price.confirmed_count,
        rejected_count=price.rejected_count,
        confidence_score=price.confidence_score,
    )


@router.post("/{price_id}/reject", response_model=PriceVoteResponse)
@limiter.limit("20/minute")
async def reject_price(
    request: Request,
    price_id: str,
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db)
):
    """Reject a price (community validation). Author cannot vote on own price."""
    price = db.query(Price).filter(Price.id == price_id).first()
    if not price:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Price not found"
        )

    # Author cannot vote on own price
    if price.user_id == user_id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Você não pode votar no próprio preço"
        )

    # Check if user already voted on this price
    existing_vote = db.query(PriceVote).filter(
        PriceVote.price_id == price_id,
        PriceVote.user_id == user_id,
    ).first()
    if existing_vote:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Você já votou neste preço"
        )

    # Create vote
    vote = PriceVote(
        id=str(uuid4()),
        price_id=price_id,
        user_id=user_id,
        vote="reject",
    )
    db.add(vote)

    # Update price counters
    price.rejected_count += 1
    price.confidence_score = max(price.confidence_score - 10, 0)

    # If rejected_count >= 3 → mark as suspicious
    if price.rejected_count >= 3:
        price.is_suspicious = True
        price.needs_review = True

    db.commit()
    db.refresh(vote)
    db.refresh(price)

    return PriceVoteResponse(
        id=vote.id,
        price_id=vote.price_id,
        user_id=vote.user_id,
        vote=vote.vote,
        created_at=vote.created_at,
        confirmed_count=price.confirmed_count,
        rejected_count=price.rejected_count,
        confidence_score=price.confidence_score,
    )


@router.get("/product/{product_id}/history", response_model=List[PriceResponse])
async def get_price_history(
    product_id: str,
    city: str = Query(...),
    days: int = Query(30, ge=1, le=365),
    limit: int = Query(100, ge=1, le=500),
    offset: int = Query(0, ge=0),
    db: Session = Depends(get_db)
):
    """Get price history for a product in a city + adjacent cities (paginado)"""
    start_date = datetime.utcnow() - timedelta(days=days)

    store_ids = _get_store_ids_for_city(db, city)
    if not store_ids:
        return []

    prices = db.query(Price).filter(
        Price.product_id == product_id,
        Price.date >= start_date,
        Price.supermarket_id.in_(store_ids),
    ).order_by(desc(Price.date)).offset(offset).limit(limit).all()

    return prices


@router.get("/product/{product_id}/compare")
async def compare_prices(
    product_id: str,
    city: str = Query(...),
    db: Session = Depends(get_db)
):
    """Compare latest prices across supermarkets in city + adjacent cities"""
    store_ids = _get_store_ids_for_city(db, city)
    if not store_ids:
        return []

    # Subquery to get latest price per supermarket
    subquery = db.query(
        Price.supermarket_id,
        func.max(Price.date).label('max_date')
    ).filter(
        Price.product_id == product_id,
        Price.supermarket_id.in_(store_ids),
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
        Supermarket.id.in_(store_ids)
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
            "date": price.date,
            "source": price.source,
            "confidence_score": price.confidence_score,
            "freshness": _compute_freshness(price.date),
            "is_stale": (datetime.utcnow() - price.date) > timedelta(days=7),
            "confirmed_count": price.confirmed_count,
            "rejected_count": price.rejected_count,
            "is_suspicious": price.is_suspicious,
            "price_id": price.id,
        })

    return result


@router.get("/product/{product_id}/lowest")
async def get_lowest_price(
    product_id: str,
    city: str = Query(...),
    days: int = Query(7, ge=1, le=30),
    db: Session = Depends(get_db)
):
    """Get lowest price for a product in the last N days (city + adjacent cities)"""
    start_date = datetime.utcnow() - timedelta(days=days)

    store_ids = _get_store_ids_for_city(db, city)
    if not store_ids:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="No prices found"
        )

    lowest_price = db.query(
        Price,
        Supermarket
    ).join(
        Supermarket
    ).filter(
        Price.product_id == product_id,
        Price.date >= start_date,
        Price.supermarket_id.in_(store_ids),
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
        },
        "source": price.source,
        "confidence_score": price.confidence_score,
    }
