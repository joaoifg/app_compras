from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from typing import List
from uuid import uuid4

from ...database import get_db
from ...schemas.supermarket import SupermarketCreate, SupermarketResponse
from ...models.supermarket import Supermarket
from ..deps import get_current_user_id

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
        longitude=supermarket_data.longitude
    )

    db.add(new_supermarket)
    db.commit()
    db.refresh(new_supermarket)

    return new_supermarket


@router.get("/", response_model=List[SupermarketResponse])
async def list_supermarkets(
    city: str = Query(...),
    limit: int = Query(50, ge=1, le=200),
    db: Session = Depends(get_db)
):
    """List supermarkets in a city"""
    supermarkets = db.query(Supermarket).filter(
        Supermarket.city == city
    ).limit(limit).all()

    return supermarkets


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
