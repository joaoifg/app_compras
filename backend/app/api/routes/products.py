from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from typing import List
from uuid import uuid4

from ...database import get_db
from ...schemas.product import ProductCreate, ProductResponse
from ...models.product import Product
from ..deps import get_current_user_id

router = APIRouter(prefix="/products")


@router.post("/", response_model=ProductResponse, status_code=status.HTTP_201_CREATED)
async def create_product(
    product_data: ProductCreate,
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db)
):
    """Create a new product or return existing one"""
    # Check if product with barcode already exists
    existing_product = db.query(Product).filter(
        Product.barcode == product_data.barcode
    ).first()

    if existing_product:
        return existing_product

    # Create new product
    new_product = Product(
        id=str(uuid4()),
        name=product_data.name,
        barcode=product_data.barcode,
        brand=product_data.brand,
        category=product_data.category
    )

    db.add(new_product)
    db.commit()
    db.refresh(new_product)

    return new_product


@router.get("/barcode/{barcode}", response_model=ProductResponse)
async def get_product_by_barcode(
    barcode: str,
    db: Session = Depends(get_db)
):
    """Get product by barcode"""
    product = db.query(Product).filter(Product.barcode == barcode).first()

    if not product:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Product not found"
        )

    return product


@router.get("/search", response_model=List[ProductResponse])
async def search_products(
    query: str = Query(..., min_length=2),
    limit: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db)
):
    """Search products by name"""
    products = db.query(Product).filter(
        Product.name.ilike(f"%{query}%")
    ).limit(limit).all()

    return products


@router.get("/{product_id}", response_model=ProductResponse)
async def get_product(
    product_id: str,
    db: Session = Depends(get_db)
):
    """Get product by ID"""
    product = db.query(Product).filter(Product.id == product_id).first()

    if not product:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Product not found"
        )

    return product
