from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from sqlalchemy import text, desc
from typing import List
from datetime import datetime, timedelta
from uuid import uuid4

from ...database import get_db
from ...schemas.shopping_list import (
    ShoppingListCreate,
    ShoppingListUpdate,
    ShoppingListResponse,
    ShoppingListItemCreate,
    ShoppingListItemUpdate,
    ShoppingListItemResponse,
)
from ...models.shopping_list import ShoppingList, shopping_list_items
from ...models.product import Product
from ...models.price import Price
from ...models.supermarket import Supermarket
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


@router.put("/{list_id}/items/{item_id}", response_model=ShoppingListItemResponse)
async def update_item(
    list_id: str,
    item_id: str,
    data: ShoppingListItemUpdate,
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db),
):
    """Update item quantity and/or price."""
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

    values = {}
    if data.quantity is not None:
        values["quantity"] = data.quantity
    if data.price is not None:
        values["price"] = data.price
    if values:
        db.execute(
            shopping_list_items.update()
            .where(
                (shopping_list_items.c.id == item_id)
                & (shopping_list_items.c.shopping_list_id == list_id)
            )
            .values(**values)
        )

    shopping_list.updated_at = datetime.utcnow()
    db.commit()

    row = db.execute(
        shopping_list_items.select().where(
            (shopping_list_items.c.id == item_id)
            & (shopping_list_items.c.shopping_list_id == list_id)
        )
    ).fetchone()
    product = db.query(Product).filter(Product.id == row.product_id).first()
    product_name = product.name if product else "Produto desconhecido"

    return ShoppingListItemResponse(
        id=row.id,
        product_id=row.product_id,
        product_name=product_name,
        quantity=row.quantity,
        is_checked=row.is_checked,
        price=row.price,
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


@router.get("/{list_id}/best-market")
async def get_best_market_for_list(
    list_id: str,
    city: str = Query(...),
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db),
):
    """
    Compara preços de todos os itens da lista entre supermercados
    e retorna qual mercado tem o melhor preço total.
    """
    # Verificar se a lista pertence ao usuário
    shopping_list = (
        db.query(ShoppingList)
        .filter(ShoppingList.id == list_id, ShoppingList.user_id == user_id)
        .first()
    )
    if not shopping_list:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Lista não encontrada"
        )

    # Buscar itens da lista
    rows = db.execute(
        shopping_list_items.select().where(
            shopping_list_items.c.shopping_list_id == list_id
        )
    ).fetchall()

    if not rows:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Lista está vazia. Adicione produtos primeiro.",
        )

    # Buscar todos os supermercados da cidade
    supermarkets = (
        db.query(Supermarket).filter(Supermarket.city == city).all()
    )

    if not supermarkets:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Nenhum supermercado encontrado em {city}",
        )

    # Para cada supermercado, calcular o total da lista
    market_totals = []
    start_date = datetime.utcnow() - timedelta(days=30)  # Preços dos últimos 30 dias

    for market in supermarkets:
        total = 0.0
        items_with_price = 0
        items_details = []

        for row in rows:
            product_id = row.product_id
            quantity = row.quantity

            # Buscar último preço confirmado (não suspeito) do produto neste mercado
            latest_price = (
                db.query(Price)
                .join(Supermarket)
                .filter(
                    Price.product_id == product_id,
                    Supermarket.id == market.id,
                    Supermarket.city == city,
                    Price.date >= start_date,
                    Price.is_suspicious == False,  # Apenas preços confirmados
                    Price.needs_review == False,
                )
                .order_by(desc(Price.date))
                .first()
            )

            if latest_price:
                item_total = latest_price.price * quantity
                total += item_total
                items_with_price += 1
                
                # Buscar nome do produto
                product = db.query(Product).filter(Product.id == product_id).first()
                product_name = product.name if product else "Produto desconhecido"
                
                items_details.append({
                    "product_name": product_name,
                    "quantity": quantity,
                    "unit_price": latest_price.price,
                    "subtotal": item_total,
                })

        if items_with_price > 0:
            market_totals.append({
                "supermarket": {
                    "id": market.id,
                    "name": market.name,
                    "city": market.city,
                },
                "total": round(total, 2),
                "items_count": items_with_price,
                "total_items": len(rows),
                "coverage_percent": round((items_with_price / len(rows)) * 100, 1),
                "items_details": items_details,
            })

    if not market_totals:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Nenhum preço encontrado para os produtos da lista nos supermercados desta cidade.",
        )

    # Ordenar por total (menor = melhor)
    market_totals.sort(key=lambda x: x["total"])

    best_market = market_totals[0]
    worst_market = market_totals[-1] if len(market_totals) > 1 else best_market
    savings = worst_market["total"] - best_market["total"] if worst_market != best_market else 0.0

    return {
        "best_market": {
            "id": best_market["supermarket"]["id"],
            "name": best_market["supermarket"]["name"],
            "city": best_market["supermarket"]["city"],
            "total": best_market["total"],
            "items_count": best_market["items_count"],
            "coverage_percent": best_market["coverage_percent"],
        },
        "savings": round(savings, 2),
        "savings_percent": round((savings / worst_market["total"]) * 100, 1) if worst_market["total"] > 0 else 0.0,
        "all_markets": [
            {
                "supermarket": m["supermarket"],
                "total": m["total"],
                "items_count": m["items_count"],
                "coverage_percent": m["coverage_percent"],
            }
            for m in market_totals
        ],
        "items_details": best_market["items_details"],  # Detalhes do melhor mercado
    }
