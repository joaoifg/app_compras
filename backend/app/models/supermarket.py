from sqlalchemy import Column, String, Float, Integer, DateTime, Index
from sqlalchemy.orm import relationship
from datetime import datetime
from ..database import Base


class Supermarket(Base):
    __tablename__ = "supermarkets"

    id = Column(String, primary_key=True)
    place_id = Column(String, unique=True, nullable=True, index=True)  # Google Places ID
    name = Column(String, nullable=False, index=True)
    address = Column(String, nullable=True)
    city = Column(String, nullable=False, index=True)
    state = Column(String, nullable=True)
    latitude = Column(Float, nullable=True)
    longitude = Column(Float, nullable=True)
    
    # Dados do Google Places
    rating = Column(Float, nullable=True)
    user_ratings_total = Column(Integer, default=0)
    phone = Column(String, nullable=True)
    website = Column(String, nullable=True)
    photo_url = Column(String, nullable=True)
    
    # Métricas calculadas
    average_savings = Column(Float, default=0.0)  # Economia média
    total_prices_count = Column(Integer, default=0)  # Total de preços registrados
    last_activity_at = Column(DateTime, nullable=True)  # Última atividade
    
    # Cache
    last_google_update = Column(DateTime, nullable=True)  # Última atualização do Google
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    # Relationships
    prices = relationship("Price", back_populates="supermarket", cascade="all, delete-orphan")
    activities = relationship("StoreActivity", back_populates="supermarket", cascade="all, delete-orphan")

    __table_args__ = (
        Index('idx_supermarket_city_name', 'city', 'name'),
        Index('idx_supermarket_location', 'latitude', 'longitude'),
        Index('idx_supermarket_place_id', 'place_id'),
    )
