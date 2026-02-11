from sqlalchemy import Column, String, Float, Index
from sqlalchemy.orm import relationship
from ..database import Base


class Supermarket(Base):
    __tablename__ = "supermarkets"

    id = Column(String, primary_key=True)
    name = Column(String, nullable=False, index=True)
    city = Column(String, nullable=False, index=True)
    latitude = Column(Float, nullable=True)
    longitude = Column(Float, nullable=True)

    # Relationships
    prices = relationship("Price", back_populates="supermarket", cascade="all, delete-orphan")

    __table_args__ = (
        Index('idx_supermarket_city_name', 'city', 'name'),
    )
