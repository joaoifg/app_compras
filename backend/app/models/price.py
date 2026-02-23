from sqlalchemy import Column, String, Numeric, DateTime, ForeignKey, Index, Boolean, Integer
from sqlalchemy.orm import relationship
from datetime import datetime
from ..database import Base


class Price(Base):
    __tablename__ = "prices"

    id = Column(String, primary_key=True)
    product_id = Column(String, ForeignKey("products.id"), nullable=False)
    supermarket_id = Column(String, ForeignKey("supermarkets.id"), nullable=False)
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    price = Column(Numeric(10, 2), nullable=False)
    date = Column(DateTime, default=datetime.utcnow, index=True)
    
    # Validação inteligente - prevenir sabotagem
    is_suspicious = Column(Boolean, default=False, nullable=False)
    needs_review = Column(Boolean, default=False, nullable=False)
    confirmed_count = Column(Integer, default=0, nullable=False)  # Quantos usuários confirmaram este preço
    rejected_count = Column(Integer, default=0, nullable=False)  # Quantos usuários rejeitaram

    # Rastreio de fonte do preço
    source = Column(String, default="manual", nullable=False)  # manual | nfc_e | ocr | instagram | api
    confidence_score = Column(Integer, default=50, nullable=False)  # 0-100
    source_ref = Column(String, nullable=True)  # URL da nota, URL do post, etc.

    # Relationships
    product = relationship("Product", back_populates="prices")
    supermarket = relationship("Supermarket", back_populates="prices")
    user = relationship("User", back_populates="prices")

    __table_args__ = (
        Index('idx_price_product_date', 'product_id', 'date'),
        Index('idx_price_supermarket_date', 'supermarket_id', 'date'),
        Index('idx_price_suspicious', 'is_suspicious'),
        Index('idx_price_needs_review', 'needs_review'),
    )
