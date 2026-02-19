from pydantic import BaseModel
from datetime import datetime
from typing import Optional


class StoreActivityResponse(BaseModel):
    id: str
    store_id: str
    product_id: str
    price_id: str
    user_id: str
    price: float
    created_at: datetime
    
    # Relacionados
    product_name: Optional[str] = None
    user_name: Optional[str] = None

    class Config:
        from_attributes = True


class StoreActivitySummary(BaseModel):
    total_prices_24h: int
    total_prices_today: int
    last_activity: Optional[datetime]
    activity_status: str  # high | medium | low
