from sqlalchemy import Column, String, Numeric, DateTime, ForeignKey, Index, Date
from sqlalchemy.orm import relationship
from sqlalchemy.ext.hybrid import hybrid_property
from datetime import datetime
from ..database import Base


class StoreActivity(Base):
    __tablename__ = "store_activity"

    id = Column(String, primary_key=True)
    store_id = Column(String, ForeignKey("supermarkets.id", ondelete="CASCADE"), nullable=False, index=True)
    product_id = Column(String, ForeignKey("products.id"), nullable=False)
    price_id = Column(String, ForeignKey("prices.id"), nullable=False)
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    
    price = Column(Numeric(10, 2), nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow, index=True)
    
    # Relationships
    supermarket = relationship("Supermarket", back_populates="activities")
    product = relationship("Product")
    price_record = relationship("Price", foreign_keys=[price_id])
    user = relationship("User")

    __table_args__ = (
        Index('idx_store_activity_store_date', 'store_id', 'created_at'),
        Index('idx_store_activity_created', 'created_at'),
    )
    
    @hybrid_property
    def activity_date(self):
        """Data da atividade (sem hora)"""
        return self.created_at.date() if self.created_at else None
