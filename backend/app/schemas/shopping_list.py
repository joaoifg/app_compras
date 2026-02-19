from pydantic import BaseModel
from datetime import datetime
from typing import List, Optional


class ShoppingListItemCreate(BaseModel):
    product_id: str
    quantity: float = 1
    price: Optional[float] = None


class ShoppingListItemUpdate(BaseModel):
    quantity: Optional[float] = None
    price: Optional[float] = None


class ShoppingListItemResponse(BaseModel):
    id: str
    product_id: str
    product_name: str
    quantity: float
    is_checked: bool
    price: Optional[float] = None


class ShoppingListCreate(BaseModel):
    name: str


class ShoppingListUpdate(BaseModel):
    name: Optional[str] = None


class ShoppingListResponse(BaseModel):
    id: str
    user_id: str
    name: str
    items: List[ShoppingListItemResponse] = []
    created_at: datetime
    updated_at: datetime
