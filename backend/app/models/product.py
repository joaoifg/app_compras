from sqlalchemy import Column, String, DateTime, Index
from sqlalchemy.orm import relationship
from datetime import datetime
from ..database import Base


class Product(Base):
    __tablename__ = "products"

    id = Column(String, primary_key=True)
    name = Column(String, nullable=False, index=True)
    barcode = Column(String, unique=True, index=True, nullable=False)
    brand = Column(String, nullable=True)
    category = Column(String, nullable=True, index=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    # Relationships
    prices = relationship("Price", back_populates="product", cascade="all, delete-orphan")

    __table_args__ = (
        Index('idx_product_name_category', 'name', 'category'),
    )
