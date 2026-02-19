from pydantic import BaseModel
from datetime import datetime
from typing import Optional


class PriceCreate(BaseModel):
    product_id: str
    supermarket_id: str
    price: float


class PriceResponse(BaseModel):
    id: str
    product_id: str
    supermarket_id: str
    user_id: str
    price: float
    date: datetime
    is_suspicious: bool = False
    needs_review: bool = False
    confirmed_count: int = 0
    rejected_count: int = 0

    class Config:
        from_attributes = True
