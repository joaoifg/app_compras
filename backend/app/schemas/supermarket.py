from pydantic import BaseModel
from typing import Optional


class SupermarketBase(BaseModel):
    name: str
    city: str
    latitude: Optional[float] = None
    longitude: Optional[float] = None


class SupermarketCreate(SupermarketBase):
    pass


class SupermarketResponse(SupermarketBase):
    id: str

    class Config:
        from_attributes = True
