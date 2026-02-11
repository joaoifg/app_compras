from pydantic import BaseModel
from datetime import datetime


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

    class Config:
        from_attributes = True
