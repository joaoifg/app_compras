from pydantic import BaseModel
from typing import Optional, List
from datetime import datetime


class SupermarketBase(BaseModel):
    name: str
    city: str
    latitude: Optional[float] = None
    longitude: Optional[float] = None


class SupermarketCreate(SupermarketBase):
    place_id: Optional[str] = None
    address: Optional[str] = None
    state: Optional[str] = None
    rating: Optional[float] = None
    user_ratings_total: Optional[int] = None
    phone: Optional[str] = None
    website: Optional[str] = None
    photo_url: Optional[str] = None


class SupermarketResponse(SupermarketBase):
    id: str
    place_id: Optional[str] = None
    address: Optional[str] = None
    state: Optional[str] = None
    rating: Optional[float] = None
    user_ratings_total: Optional[int] = None
    phone: Optional[str] = None
    website: Optional[str] = None
    photo_url: Optional[str] = None
    average_savings: float = 0.0
    total_prices_count: int = 0
    last_activity_at: Optional[datetime] = None
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


class NearbySupermarketResponse(BaseModel):
    """Resposta para supermercados próximos com métricas calculadas"""
    id: str
    name: str
    address: Optional[str] = None
    city: str
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    rating: Optional[float] = None

    # Métricas calculadas
    distance_km: Optional[float] = None
    distance_m: Optional[int] = None
    average_savings: float = 0.0
    activity_status: str = "low"  # high | medium | low
    prices_today: int = 0
    last_activity_minutes_ago: Optional[int] = None
    score: Optional[float] = None
    rank: Optional[int] = None
    user_price_count: Optional[int] = None

    # Promoções inferidas e status de atualização
    promo_count: int = 0  # Produtos abaixo da média da cidade (-10%)
    update_status: str = "old"  # very_recent | today | recent | old
    last_updated_hours_ago: Optional[float] = None

    class Config:
        from_attributes = True


class StorePromotionResponse(BaseModel):
    """Produto em promoção numa loja (preço abaixo da média da cidade -10%)."""
    product_id: str
    product_name: str
    barcode: Optional[str] = None
    store_price: float
    city_average: float
    discount_percent: float
    date: str
