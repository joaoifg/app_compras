from fastapi import APIRouter, Depends, HTTPException, Query, Request, status
from sqlalchemy.orm import Session
from sqlalchemy import func, desc, and_, or_
from typing import List, Optional
from uuid import uuid4
from datetime import datetime, timedelta
import math
import unicodedata

from ...database import get_db
from ...schemas.supermarket import (
    SupermarketCreate,
    SupermarketResponse,
    NearbySupermarketResponse,
    StorePromotionResponse,
)
from ...schemas.store_activity import StoreActivityResponse, StoreActivitySummary
from ...models.supermarket import Supermarket
from ...models.store_activity import StoreActivity
from ...models.price import Price
from ...models.product import Product
from ...models.user import User
from ..deps import get_current_user_id, get_current_user
from ...services.overpass_service import fetch_and_save_by_city, fetch_and_save_by_coords
from ...constants.adjacent_cities import get_cities_with_adjacent
from ...rate_limit import limiter

import logging
logger = logging.getLogger(__name__)

router = APIRouter(prefix="/supermarkets")


@router.post("/", response_model=SupermarketResponse, status_code=status.HTTP_201_CREATED)
async def create_supermarket(
    supermarket_data: SupermarketCreate,
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db)
):
    """Create a new supermarket"""
    # Check if supermarket already exists
    existing = db.query(Supermarket).filter(
        Supermarket.name == supermarket_data.name,
        Supermarket.city == supermarket_data.city
    ).first()

    if existing:
        return existing

    new_supermarket = Supermarket(
        id=str(uuid4()),
        name=supermarket_data.name,
        city=supermarket_data.city,
        latitude=supermarket_data.latitude,
        longitude=supermarket_data.longitude,
        place_id=supermarket_data.place_id,
        address=supermarket_data.address,
        state=supermarket_data.state,
        rating=supermarket_data.rating,
        user_ratings_total=supermarket_data.user_ratings_total,
        phone=supermarket_data.phone,
        website=supermarket_data.website,
        photo_url=supermarket_data.photo_url,
    )

    db.add(new_supermarket)
    db.commit()
    db.refresh(new_supermarket)

    return new_supermarket


def _normalize_city(city: str) -> str:
    """Normaliza cidade para comparação (lowercase, sem acentos, trim)."""
    if not city:
        return ""
    s = unicodedata.normalize("NFD", city.lower().strip())
    s = "".join(c for c in s if unicodedata.category(c) != "Mn")
    return s


def _query_stores_by_cities(db: Session, city_original: str, limit: int = 200) -> list:
    """Busca supermercados filtrando no DB por ILIKE nas cidades (+ adjacentes).
    Usa ILIKE para case-insensitive; filtra acento em Python sobre o resultado reduzido."""
    cities_expanded = get_cities_with_adjacent(city_original)
    norm_set = {_normalize_city(c) for c in cities_expanded}

    # Filtrar no DB com ILIKE (reduz drasticamente o volume)
    ilike_filters = [func.lower(Supermarket.city).ilike(f"%{c}%") for c in cities_expanded]
    if not ilike_filters:
        return []

    candidates = db.query(Supermarket).filter(or_(*ilike_filters)).limit(limit * 2).all()

    # Refinamento em Python para acentos (sobre set pequeno)
    return [s for s in candidates if _normalize_city(s.city) in norm_set][:limit]


@router.get("/", response_model=List[SupermarketResponse])
async def list_supermarkets(
    city: str = Query(...),
    limit: int = Query(50, ge=1, le=200),
    db: Session = Depends(get_db)
):
    """List supermarkets in a city + adjacentes (busca case-insensitive e sem acentos)."""
    norm = _normalize_city(city)
    if not norm:
        return []

    matched = _query_stores_by_cities(db, city, limit)

    # Auto-fetch do Overpass se nenhum resultado
    if not matched:
        try:
            inserted = fetch_and_save_by_city(db, city)
            if inserted > 0:
                matched = _query_stores_by_cities(db, city, limit)
        except Exception as e:
            logger.warning("Overpass auto-fetch falhou em GET /supermarkets: %s", e)

    return matched


def _haversine_distance(lat1: float, lon1: float, lat2: float, lon2: float) -> Optional[float]:
    """Calcula distância em km entre duas coordenadas usando fórmula de Haversine"""
    if not all([lat1, lon1, lat2, lon2]):
        return None
    
    R = 6371  # Raio da Terra em km
    dlat = math.radians(lat2 - lat1)
    dlon = math.radians(lon2 - lon1)
    a = (
        math.sin(dlat / 2) ** 2 +
        math.cos(math.radians(lat1)) * math.cos(math.radians(lat2)) *
        math.sin(dlon / 2) ** 2
    )
    c = 2 * math.asin(math.sqrt(a))
    return R * c


def _calculate_activity_status(db: Session, store_id: str) -> str:
    """Calcula status de atividade da loja: high | medium | low"""
    now = datetime.utcnow()
    six_hours_ago = now - timedelta(hours=6)
    twenty_four_hours_ago = now - timedelta(hours=24)
    
    # Preços nas últimas 6 horas
    recent_6h = db.query(StoreActivity).filter(
        StoreActivity.store_id == store_id,
        StoreActivity.created_at >= six_hours_ago
    ).count()
    
    # Preços nas últimas 24 horas
    recent_24h = db.query(StoreActivity).filter(
        StoreActivity.store_id == store_id,
        StoreActivity.created_at >= twenty_four_hours_ago
    ).count()
    
    if recent_6h >= 10:
        return "high"
    elif recent_24h >= 3:
        return "medium"
    else:
        return "low"


def _calculate_score(
    average_savings: float,
    distance_km: Optional[float],
    activity_status: str,
    rating: Optional[float],
    promo_count: int = 0
) -> float:
    """
    Calcula score de ranking.
    Nova fórmula: promoções pesam mais.
    score = (promo_count * 4) + (economy * 2) + (activity * 1.5) - (distance * 1.2)
    """
    if distance_km is None:
        distance_km = 999
    promo_score = min(promo_count * 4, 40)  # Máx 40
    savings_score = min(average_savings * 2, 25)  # Máx 25
    activity_scores = {"high": 15, "medium": 8, "low": 0}
    activity_score = activity_scores.get(activity_status, 0)
    distance_penalty = distance_km * 1.2
    rating_bonus = (rating * 2) if rating else 0
    return promo_score + savings_score + activity_score + rating_bonus - min(distance_penalty, 30)


def _get_update_status(last_activity_minutes_ago: Optional[int]) -> str:
    """very_recent <=6h | today <=24h | recent <=3d | old >3d"""
    if last_activity_minutes_ago is None:
        return "old"
    h = last_activity_minutes_ago / 60
    if h <= 6:
        return "very_recent"
    if h <= 24:
        return "today"
    if h <= 72:  # 3 dias
        return "recent"
    return "old"


def _get_city_avg_by_product(db: Session, city_norm: str, city_original: str = "") -> dict:
    """Média ponderada por confidence_score por produto na cidade + adjacentes (30 dias, preços confirmados)."""
    start = datetime.utcnow() - timedelta(days=30)

    # Buscar store_ids filtrando no DB (evita carregar todos)
    effective_city = city_original or city_norm
    stores = _query_stores_by_cities(db, effective_city, limit=500) if effective_city else []
    store_ids = [s.id for s in stores]
    if not store_ids:
        return {}

    # Fetch prices with confidence_score for weighted average
    prices = (
        db.query(Price.product_id, Price.price, Price.confidence_score)
        .filter(
            Price.supermarket_id.in_(store_ids),
            Price.date >= start,
            Price.is_suspicious == False,
            Price.needs_review == False,
        )
        .all()
    )

    # Calculate weighted average: Σ(price × confidence) / Σ(confidence)
    from collections import defaultdict
    product_data: dict[str, list] = defaultdict(list)
    for pid, price_val, conf in prices:
        product_data[pid].append((price_val, conf if conf > 0 else 1))

    result = {}
    for pid, entries in product_data.items():
        total_weight = sum(conf for _, conf in entries)
        if total_weight > 0:
            result[pid] = sum(p * c for p, c in entries) / total_weight
        else:
            result[pid] = sum(p for p, _ in entries) / len(entries)

    return result


def _count_promo_products(db: Session, store_id: str, city_avg: dict) -> int:
    """Conta produtos da loja com preço < média cidade - 10%."""
    if not city_avg:
        return 0
    start = datetime.utcnow() - timedelta(days=7)
    subq = (
        db.query(
            Price.product_id,
            func.max(Price.date).label("max_date")
        )
        .filter(
            Price.supermarket_id == store_id,
            Price.date >= start,
            Price.is_suspicious == False,
        )
        .group_by(Price.product_id)
    )
    count = 0
    for pid, max_date in subq:
        avg_city = city_avg.get(pid)
        if avg_city is None or avg_city <= 0:
            continue
        last = db.query(Price).filter(
            Price.supermarket_id == store_id,
            Price.product_id == pid,
            Price.date == max_date,
        ).first()
        if last and last.price < avg_city * 0.90:
            count += 1
    return count


@router.get("/nearby", response_model=List[NearbySupermarketResponse])
async def get_nearby_supermarkets(
    lat: float = Query(..., description="Latitude do usuário"),
    lng: float = Query(..., description="Longitude do usuário"),
    radius: float = Query(5000, ge=100, le=50000, description="Raio em metros (5km padrão)"),
    city: Optional[str] = Query(None),
    sort: str = Query("distance", regex="^(score|distance|savings|activity)$"),
    db: Session = Depends(get_db)
):
    """
    Supermercados próximos filtrados rigorosamente pelo raio informado.
    Sempre usa geolocalização (lat/lng) como filtro principal.
    """
    radius_km = radius / 1000

    # Bounding box pre-filter (1 grau ≈ 111km) — reduz drasticamente a query
    lat_delta = radius_km / 111.0
    lng_delta = radius_km / (111.0 * max(math.cos(math.radians(lat)), 0.01))
    candidates = db.query(Supermarket).filter(
        Supermarket.latitude.isnot(None),
        Supermarket.longitude.isnot(None),
        Supermarket.latitude.between(lat - lat_delta, lat + lat_delta),
        Supermarket.longitude.between(lng - lng_delta, lng + lng_delta),
    ).all()

    base = []
    city_norm = _normalize_city(city or "")
    city_avg = _get_city_avg_by_product(db, city_norm, city_original=city or "") if city_norm else {}
    user_store_map = {}

    for s in candidates:
        d = _haversine_distance(lat, lng, s.latitude, s.longitude)
        if d is not None and d <= radius_km:
            base.append((s, d))

    # Auto-fetch do Overpass se nenhum resultado no raio
    if not base:
        try:
            inserted = fetch_and_save_by_coords(
                db, lat, lng, radius_m=int(radius), city_hint=city or ""
            )
            if inserted > 0:
                retry = db.query(Supermarket).filter(
                    Supermarket.latitude.isnot(None),
                    Supermarket.longitude.isnot(None),
                    Supermarket.latitude.between(lat - lat_delta, lat + lat_delta),
                    Supermarket.longitude.between(lng - lng_delta, lng + lng_delta),
                ).all()
                for s in retry:
                    d = _haversine_distance(lat, lng, s.latitude, s.longitude)
                    if d is not None and d <= radius_km:
                        base.append((s, d))
        except Exception as e:
            logger.warning("Overpass auto-fetch falhou em /nearby: %s", e)

    now = datetime.utcnow()
    today_start = datetime(now.year, now.month, now.day)
    results = []
    for store, dist_km in base:
        r = _build_store_result(db, store, user_store_map, city_avg, now, today_start, lat, lng)
        r["distance_km"] = round(dist_km, 2)
        r["distance_m"] = int(dist_km * 1000)
        results.append(r)

    if sort == "distance":
        results.sort(key=lambda x: x.get("distance_km") or 999)
    elif sort == "savings":
        results.sort(key=lambda x: x["average_savings"], reverse=True)
    elif sort == "activity":
        ao = {"high": 3, "medium": 2, "low": 1}
        results.sort(key=lambda x: ao.get(x["activity_status"], 0), reverse=True)
    else:
        results.sort(key=lambda x: x.get("score") or 0, reverse=True)

    for i, r in enumerate(results, 1):
        r["rank"] = i
    return results


def _build_store_result(
    db: Session, store: Supermarket, user_store_map: dict, city_avg: dict,
    now: datetime, today_start: datetime, lat: Optional[float], lng: Optional[float]
) -> dict:
    """Constrói dict de resultado para uma loja."""
    activity_status = _calculate_activity_status(db, store.id)
    prices_today = db.query(StoreActivity).filter(
        StoreActivity.store_id == store.id,
        StoreActivity.created_at >= today_start
    ).count()
    last_act = db.query(StoreActivity).filter(
        StoreActivity.store_id == store.id
    ).order_by(desc(StoreActivity.created_at)).first()
    last_activity_minutes_ago = int((now - last_act.created_at).total_seconds() / 60) if last_act else None
    update_status = _get_update_status(last_activity_minutes_ago)
    last_updated_hours_ago = last_activity_minutes_ago / 60.0 if last_activity_minutes_ago is not None else None
    promo_count = _count_promo_products(db, store.id, city_avg)

    dist_km = None
    if lat is not None and lng is not None and store.latitude and store.longitude:
        dist_km = _haversine_distance(lat, lng, store.latitude, store.longitude)

    score = _calculate_score(
        store.average_savings or 0,
        dist_km,
        activity_status,
        store.rating,
        promo_count=promo_count
    )
    return {
        "id": store.id,
        "name": store.name,
        "address": store.address,
        "city": store.city,
        "latitude": store.latitude,
        "longitude": store.longitude,
        "rating": store.rating,
        "distance_km": round(dist_km, 2) if dist_km is not None else None,
        "distance_m": int(dist_km * 1000) if dist_km is not None else None,
        "average_savings": store.average_savings or 0.0,
        "activity_status": activity_status,
        "prices_today": prices_today,
        "last_activity_minutes_ago": last_activity_minutes_ago,
        "score": round(score, 1),
        "user_price_count": user_store_map.get(store.id, 0),
        "promo_count": promo_count,
        "update_status": update_status,
        "last_updated_hours_ago": round(last_updated_hours_ago, 1) if last_updated_hours_ago is not None else None,
    }


@router.get("/for-me", response_model=List[NearbySupermarketResponse])
async def get_supermarkets_for_me(
    city: Optional[str] = Query(None, description="Cidade (usa user.city se omitido)"),
    lat: Optional[float] = Query(None),
    lng: Optional[float] = Query(None),
    radius: float = Query(5000, ge=100, le=50000, description="Raio em metros (5km padrão)"),
    sort: str = Query("distance", regex="^(score|distance|savings|activity)$"),
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Supermercados para o usuário. Sempre filtra por raio quando lat/lng disponíveis.
    Se só cidade (sem GPS), busca por cidade mas limitado a 100 resultados.
    """
    user_id = user.id
    effective_city = (city or user.city or "").strip()
    radius_km = radius / 1000

    user_store_map = {
        r[0]: r[1] for r in
        db.query(Price.supermarket_id, func.count(Price.id))
        .filter(Price.user_id == user_id)
        .group_by(Price.supermarket_id)
    }

    city_norm = _normalize_city(effective_city)
    city_avg = _get_city_avg_by_product(db, city_norm, city_original=effective_city) if city_norm else {}

    base_stores = []

    if lat is not None and lng is not None:
        # Bounding box pre-filter
        lat_delta = radius_km / 111.0
        lng_delta = radius_km / (111.0 * max(math.cos(math.radians(lat)), 0.01))
        candidates = db.query(Supermarket).filter(
            Supermarket.latitude.isnot(None),
            Supermarket.longitude.isnot(None),
            Supermarket.latitude.between(lat - lat_delta, lat + lat_delta),
            Supermarket.longitude.between(lng - lng_delta, lng + lng_delta),
        ).all()

        for s in candidates:
            d = _haversine_distance(lat, lng, s.latitude, s.longitude)
            if d is not None and d <= radius_km:
                base_stores.append((s, d))

        # Auto-fetch do Overpass se nenhum resultado no raio
        if not base_stores:
            try:
                inserted = fetch_and_save_by_coords(
                    db, lat, lng, radius_m=int(radius), city_hint=effective_city
                )
                if inserted > 0:
                    retry = db.query(Supermarket).filter(
                        Supermarket.latitude.isnot(None),
                        Supermarket.longitude.isnot(None),
                        Supermarket.latitude.between(lat - lat_delta, lat + lat_delta),
                        Supermarket.longitude.between(lng - lng_delta, lng + lng_delta),
                    ).all()
                    for s in retry:
                        d = _haversine_distance(lat, lng, s.latitude, s.longitude)
                        if d is not None and d <= radius_km:
                            base_stores.append((s, d))
            except Exception as e:
                logger.warning("Overpass auto-fetch por coords falhou em /for-me: %s", e)

    elif city_norm:
        # Sem GPS, fallback por cidade + adjacentes (sem filtro de raio possível)
        matched = _query_stores_by_cities(db, effective_city, limit=100)
        base_stores = [(s, None) for s in matched]

        if not base_stores:
            try:
                inserted = fetch_and_save_by_city(db, effective_city)
                if inserted > 0:
                    matched = _query_stores_by_cities(db, effective_city, limit=100)
                    base_stores = [(s, None) for s in matched]
            except Exception as e:
                logger.warning("Overpass auto-fetch por cidade falhou em /for-me: %s", e)

    if not base_stores:
        return []

    now = datetime.utcnow()
    today_start = datetime(now.year, now.month, now.day)

    results = []
    seen = set()

    # 1. Mercados onde o usuário compra (prioridade, mas só se dentro do raio)
    for store_id, _ in sorted(user_store_map.items(), key=lambda x: -x[1]):
        if store_id in seen:
            continue
        match = next(((s, d) for s, d in base_stores if s.id == store_id), None)
        if not match:
            continue
        store, dist = match
        seen.add(store.id)
        r = _build_store_result(db, store, user_store_map, city_avg, now, today_start, lat, lng)
        if dist is not None:
            r["distance_km"] = round(dist, 2)
            r["distance_m"] = int(dist * 1000)
        results.append(r)

    # 2. Resto da base
    for store, dist_km in base_stores:
        if store.id in seen:
            continue
        seen.add(store.id)
        r = _build_store_result(db, store, user_store_map, city_avg, now, today_start, lat, lng)
        if dist_km is not None:
            r["distance_km"] = round(dist_km, 2)
            r["distance_m"] = int(dist_km * 1000)
        results.append(r)

    user_results = [r for r in results if r.get("user_price_count", 0) > 0]
    other_results = [r for r in results if r.get("user_price_count", 0) == 0]

    if sort == "distance":
        user_results.sort(key=lambda x: x.get("distance_km") or 999)
        other_results.sort(key=lambda x: x.get("distance_km") or 999)
    elif sort == "savings":
        other_results.sort(key=lambda x: x["average_savings"], reverse=True)
    elif sort == "activity":
        ao = {"high": 3, "medium": 2, "low": 1}
        other_results.sort(key=lambda x: ao.get(x["activity_status"], 0), reverse=True)
    else:
        other_results.sort(key=lambda x: x.get("score") or 0, reverse=True)

    final = user_results + other_results
    for i, r in enumerate(final, 1):
        r["rank"] = i
    return final


@router.post("/fetch-region")
@limiter.limit("5/minute")
async def fetch_region(
    request: Request,
    city: Optional[str] = Query(None, description="Cidade para buscar supermercados"),
    lat: Optional[float] = Query(None),
    lng: Optional[float] = Query(None),
    radius: int = Query(15000, ge=1000, le=50000, description="Raio em metros (só para coords)"),
    db: Session = Depends(get_db)
):
    """
    Endpoint de debug: busca supermercados do Overpass/OSM e salva no banco.
    Aceita city ou lat/lng.
    """
    if city:
        inserted = fetch_and_save_by_city(db, city)
        return {"source": "overpass", "city": city, "inserted": inserted}
    elif lat is not None and lng is not None:
        inserted = fetch_and_save_by_coords(db, lat, lng, radius_m=radius)
        return {"source": "overpass", "lat": lat, "lng": lng, "radius_m": radius, "inserted": inserted}
    else:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Informe 'city' ou 'lat'+'lng'"
        )


@router.get("/{supermarket_id}/promotions", response_model=List[StorePromotionResponse])
async def get_store_promotions(
    supermarket_id: str,
    city: str = Query(..., description="Cidade para calcular média"),
    days: int = Query(7, ge=1, le=30, description="Dias para considerar preços"),
    db: Session = Depends(get_db),
):
    """
    Lista produtos em promoção numa loja (preço abaixo da média da cidade -10%).
    Retorna detalhes: nome do produto, preço na loja, média da cidade, % desconto.
    """
    supermarket = db.query(Supermarket).filter(Supermarket.id == supermarket_id).first()
    if not supermarket:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Supermarket not found")

    city_norm = _normalize_city(city)
    if not city_norm:
        return []

    city_avg = _get_city_avg_by_product(db, city_norm, city_original=city)
    if not city_avg:
        return []

    start = datetime.utcnow() - timedelta(days=days)

    # Último preço de cada produto na loja
    subq = (
        db.query(
            Price.product_id,
            func.max(Price.date).label("max_date"),
        )
        .filter(
            Price.supermarket_id == supermarket_id,
            Price.date >= start,
            Price.is_suspicious == False,
        )
        .group_by(Price.product_id)
    )

    promotions = []
    for pid, max_date in subq:
        avg_city = city_avg.get(pid)
        if avg_city is None or avg_city <= 0:
            continue
        last = (
            db.query(Price)
            .filter(
                Price.supermarket_id == supermarket_id,
                Price.product_id == pid,
                Price.date == max_date,
            )
            .first()
        )
        if not last or last.price >= avg_city * 0.90:
            continue

        product = db.query(Product).filter(Product.id == pid).first()
        if not product:
            continue

        discount_pct = round((1 - last.price / avg_city) * 100, 1)
        promotions.append(
            StorePromotionResponse(
                product_id=pid,
                product_name=product.name,
                barcode=product.barcode,
                store_price=round(last.price, 2),
                city_average=round(float(avg_city), 2),
                discount_percent=discount_pct,
                date=max_date.isoformat() if hasattr(max_date, "isoformat") else str(max_date),
            )
        )

    # Ordena por maior desconto
    promotions.sort(key=lambda p: p.discount_percent, reverse=True)
    return promotions


@router.get("/{supermarket_id}", response_model=SupermarketResponse)
async def get_supermarket(
    supermarket_id: str,
    db: Session = Depends(get_db)
):
    """Get supermarket by ID"""
    supermarket = db.query(Supermarket).filter(
        Supermarket.id == supermarket_id
    ).first()

    if not supermarket:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Supermarket not found"
        )

    return supermarket


@router.get("/{supermarket_id}/activity", response_model=dict)
async def get_supermarket_activity(
    supermarket_id: str,
    hours: int = Query(24, ge=1, le=168, description="Horas para buscar atividade"),
    db: Session = Depends(get_db)
):
    """
    Retorna atividade recente de uma loja específica.
    Mostra últimos preços registrados e estatísticas.
    """
    supermarket = db.query(Supermarket).filter(
        Supermarket.id == supermarket_id
    ).first()
    
    if not supermarket:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Supermarket not found"
        )
    
    # Calcular período
    now = datetime.utcnow()
    start_time = now - timedelta(hours=hours)
    today_start = datetime(now.year, now.month, now.day)
    
    # Buscar atividades recentes (com dados do preço para source/freshness)
    activities = db.query(
        StoreActivity,
        Product.name.label("product_name"),
        User.name.label("user_name"),
        Price,
    ).join(
        Product, StoreActivity.product_id == Product.id
    ).join(
        User, StoreActivity.user_id == User.id
    ).outerjoin(
        Price, StoreActivity.price_id == Price.id
    ).filter(
        StoreActivity.store_id == supermarket_id,
        StoreActivity.created_at >= start_time
    ).order_by(
        desc(StoreActivity.created_at)
    ).limit(50).all()
    
    # Contar estatísticas
    total_24h = db.query(StoreActivity).filter(
        StoreActivity.store_id == supermarket_id,
        StoreActivity.created_at >= (now - timedelta(hours=24))
    ).count()
    
    total_today = db.query(StoreActivity).filter(
        StoreActivity.store_id == supermarket_id,
        StoreActivity.created_at >= today_start
    ).count()
    
    last_activity = db.query(StoreActivity).filter(
        StoreActivity.store_id == supermarket_id
    ).order_by(desc(StoreActivity.created_at)).first()
    
    activity_status = _calculate_activity_status(db, supermarket_id)
    
    # Formatar atividades
    activity_list = []
    for activity, product_name, user_name, price_obj in activities:
        delta = now - activity.created_at
        minutes_ago = int(delta.total_seconds() / 60)

        # Compute freshness from price date
        price_date = price_obj.date if price_obj else activity.created_at
        age = now - price_date
        if age <= timedelta(hours=24):
            freshness = "fresh"
        elif age <= timedelta(days=3):
            freshness = "recent"
        elif age <= timedelta(days=7):
            freshness = "aging"
        else:
            freshness = "stale"

        item = {
            "id": activity.id,
            "product_name": product_name,
            "price": activity.price,
            "minutes_ago": minutes_ago,
            "hours_ago": round(minutes_ago / 60, 1),
            "user_name": user_name,
            "created_at": activity.created_at.isoformat(),
            "source": price_obj.source if price_obj else "manual",
            "freshness": freshness,
            "confidence_score": price_obj.confidence_score if price_obj else 50,
            "confirmed_count": price_obj.confirmed_count if price_obj else 0,
            "rejected_count": price_obj.rejected_count if price_obj else 0,
            "is_suspicious": price_obj.is_suspicious if price_obj else False,
            "price_id": price_obj.id if price_obj else None,
        }
        activity_list.append(item)
    
    return {
        "store": {
            "id": supermarket.id,
            "name": supermarket.name,
            "address": supermarket.address,
            "city": supermarket.city,
        },
        "activity": activity_list,
        "summary": {
            "total_prices_24h": total_24h,
            "total_prices_today": total_today,
            "last_activity": last_activity.created_at.isoformat() if last_activity else None,
            "activity_status": activity_status,
        }
    }
