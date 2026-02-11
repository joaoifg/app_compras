from sqlalchemy import Column, String, DateTime, ForeignKey, Boolean, Float, Table
from sqlalchemy.orm import relationship
from datetime import datetime
from ..database import Base


# Association table for many-to-many relationship with additional fields
shopping_list_items = Table(
    'shopping_list_items',
    Base.metadata,
    Column('id', String, primary_key=True),
    Column('shopping_list_id', String, ForeignKey('shopping_lists.id', ondelete='CASCADE')),
    Column('product_id', String, ForeignKey('products.id')),
    Column('quantity', Float, default=1),
    Column('is_checked', Boolean, default=False),
    Column('price', Float, nullable=True)
)


class ShoppingList(Base):
    __tablename__ = "shopping_lists"

    id = Column(String, primary_key=True)
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    name = Column(String, nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    # Relationships
    user = relationship("User", back_populates="shopping_lists")
