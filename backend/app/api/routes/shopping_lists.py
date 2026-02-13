from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from sqlalchemy import text
from typing import List
from datetime import datetime
from uuid import uuid4

from ...database import get_db
from ...schemas.shopping_list import (
    ShoppingListCreate,
    ShoppingListUpdate,
    ShoppingListResponse,
    ShoppingListItemCreate,
    ShoppingListItemResponse,
)
from ...models.shopping_list import ShoppingList, shopping_list_items
from ...models.product import Product
from ..deps import get_current_user_id

router = APIRouter(prefix="/shopping-lists")


def _build_list_response(db: Session, shopping_list: ShoppingList) -> ShoppingListResponse:
    """Build response with items joined to product names."""
    rows = db.execute(
        shopping_list_items.select().where(
            shopping_list_items.c.shopping_list_id == shopping_list.id
        )
    ).fetchall()

    items = []
    for row in rows:
        product = db.query(Product).filter(Product.id == row.product_id).first()
        product_name = product.name if product else "Produto desconhecido"
        items.append(
            ShoppingListItemResponse(
                id=row.id,
                product_id=row.product_id,
                product_name=product_name,
                quantity=row.quantity,
                is_checked=row.is_checked,
                price=row.price,
            )
        )

    return ShoppingListResponse(
        id=shopping_list.id,
        user_id=shopping_list.user_id,
        name=shopping_list.name,
        items=items,
        created_at=shopping_list.created_at,
        updated_at=shopping_list.updated_at,
    )


@router.get("/", response_model=List[ShoppingListResponse])
async def get_shopping_lists(
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db),
):
    """Get all shopping lists for current user."""
    lists = (
        db.query(ShoppingList)
        .filter(ShoppingList.user_id == user_id)
        .order_by(ShoppingList.updated_at.desc())
        .all()
    )
    return [_build_list_response(db, sl) for sl in lists]


@router.post("/", response_model=ShoppingListResponse, status_code=status.HTTP_201_CREATED)
async def create_shopping_list(
    data: ShoppingListCreate,
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db),
):
    """Create a new shopping list."""
    now = datetime.utcnow()
    shopping_list = ShoppingList(
        id=str(uuid4()),
        user_id=user_id,
        name=data.name,
        created_at=now,
        updated_at=now,
    )
    db.add(shopping_list)
    db.commit()
    db.refresh(shopping_list)
    return _build_list_response(db, shopping_list)


@router.get("/{list_id}", response_model=ShoppingListResponse)
async def get_shopping_list(
    list_id: str,
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db),
):
    """Get a specific shopping list."""
    shopping_list = (
        db.query(ShoppingList)
        .filter(ShoppingList.id == list_id, ShoppingList.user_id == user_id)
        .first()
    )
    if not shopping_list:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Lista não encontrada")
    return _build_list_response(db, shopping_list)


@router.put("/{list_id}", response_model=ShoppingListResponse)
async def update_shopping_list(
    list_id: str,
    data: ShoppingListUpdate,
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db),
):
    """Update a shopping list."""
    shopping_list = (
        db.query(ShoppingList)
        .filter(ShoppingList.id == list_id, ShoppingList.user_id == user_id)
        .first()
    )
    if not shopping_list:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Lista não encontrada")

    if data.name is not None:
        shopping_list.name = data.name
    shopping_list.updated_at = datetime.utcnow()

    db.commit()
    db.refresh(shopping_list)
    return _build_list_response(db, shopping_list)


@router.delete("/{list_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_shopping_list(
    list_id: str,
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db),
):
    """Delete a shopping list."""
    shopping_list = (
        db.query(ShoppingList)
        .filter(ShoppingList.id == list_id, ShoppingList.user_id == user_id)
        .first()
    )
    if not shopping_list:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Lista não encontrada")

    # Delete items first
    db.execute(
        shopping_list_items.delete().where(
            shopping_list_items.c.shopping_list_id == list_id
        )
    )
    db.delete(shopping_list)
    db.commit()


@router.post("/{list_id}/items", response_model=ShoppingListItemResponse, status_code=status.HTTP_201_CREATED)
async def add_item_to_list(
    list_id: str,
    item_data: ShoppingListItemCreate,
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db),
):
    """Add an item to a shopping list."""
    shopping_list = (
        db.query(ShoppingList)
        .filter(ShoppingList.id == list_id, ShoppingList.user_id == user_id)
        .first()
    )
    if not shopping_list:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Lista não encontrada")

    product = db.query(Product).filter(Product.id == item_data.product_id).first()
    if not product:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Produto não encontrado")

    item_id = str(uuid4())
    db.execute(
        shopping_list_items.insert().values(
            id=item_id,
            shopping_list_id=list_id,
            product_id=item_data.product_id,
            quantity=item_data.quantity,
            is_checked=False,
            price=item_data.price,
        )
    )

    shopping_list.updated_at = datetime.utcnow()
    db.commit()

    return ShoppingListItemResponse(
        id=item_id,
        product_id=item_data.product_id,
        product_name=product.name,
        quantity=item_data.quantity,
        is_checked=False,
        price=item_data.price,
    )


@router.put("/{list_id}/items/{item_id}/toggle", response_model=ShoppingListItemResponse)
async def toggle_item(
    list_id: str,
    item_id: str,
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db),
):
    """Toggle the checked state of an item."""
    shopping_list = (
        db.query(ShoppingList)
        .filter(ShoppingList.id == list_id, ShoppingList.user_id == user_id)
        .first()
    )
    if not shopping_list:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Lista não encontrada")

    row = db.execute(
        shopping_list_items.select().where(
            (shopping_list_items.c.id == item_id)
            & (shopping_list_items.c.shopping_list_id == list_id)
        )
    ).fetchone()

    if not row:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Item não encontrado")

    new_checked = not row.is_checked
    db.execute(
        shopping_list_items.update()
        .where(shopping_list_items.c.id == item_id)
        .values(is_checked=new_checked)
    )

    shopping_list.updated_at = datetime.utcnow()
    db.commit()

    product = db.query(Product).filter(Product.id == row.product_id).first()
    product_name = product.name if product else "Produto desconhecido"

    return ShoppingListItemResponse(
        id=row.id,
        product_id=row.product_id,
        product_name=product_name,
        quantity=row.quantity,
        is_checked=new_checked,
        price=row.price,
    )


@router.delete("/{list_id}/items/{item_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_item(
    list_id: str,
    item_id: str,
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db),
):
    """Delete an item from a shopping list."""
    shopping_list = (
        db.query(ShoppingList)
        .filter(ShoppingList.id == list_id, ShoppingList.user_id == user_id)
        .first()
    )
    if not shopping_list:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Lista não encontrada")

    result = db.execute(
        shopping_list_items.delete().where(
            (shopping_list_items.c.id == item_id)
            & (shopping_list_items.c.shopping_list_id == list_id)
        )
    )
    if result.rowcount == 0:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Item não encontrado")

    shopping_list.updated_at = datetime.utcnow()
    db.commit()
