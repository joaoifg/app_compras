from pydantic import BaseModel, Field, computed_field
from datetime import datetime, timedelta
from typing import Optional
from enum import Enum


class PriceSource(str, Enum):
    manual = "manual"
    nfc_e = "nfc_e"
    ocr = "ocr"
    instagram = "instagram"
    api = "api"


# Confidence score padrão por fonte
SOURCE_CONFIDENCE: dict[str, int] = {
    "manual": 50,
    "nfc_e": 100,
    "ocr": 80,
    "instagram": 60,
    "api": 70,
}


class PriceCreate(BaseModel):
    product_id: str
    supermarket_id: str
    price: float = Field(..., gt=0, lt=100000, description="Preço em R$ (0.01 a 99.999)")
    source: PriceSource = PriceSource.manual
    source_ref: Optional[str] = None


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
    source: str = "manual"
    confidence_score: int = 50
    source_ref: Optional[str] = None

    @computed_field
    @property
    def is_stale(self) -> bool:
        return datetime.utcnow() - self.date > timedelta(days=7)

    @computed_field
    @property
    def freshness(self) -> str:
        age = datetime.utcnow() - self.date
        if age <= timedelta(hours=24):
            return "fresh"
        elif age <= timedelta(days=3):
            return "recent"
        elif age <= timedelta(days=7):
            return "aging"
        else:
            return "stale"

    class Config:
        from_attributes = True


class PriceVoteResponse(BaseModel):
    id: str
    price_id: str
    user_id: str
    vote: str
    created_at: datetime
    confirmed_count: int
    rejected_count: int
    confidence_score: int

    class Config:
        from_attributes = True
