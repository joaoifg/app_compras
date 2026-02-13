from sqlalchemy import Column, String, Integer, DateTime, ForeignKey
from sqlalchemy.orm import relationship
from datetime import datetime
from ..database import Base


class UserScore(Base):
    __tablename__ = "user_scores"

    id = Column(String, primary_key=True)
    user_id = Column(String, ForeignKey("users.id"), nullable=False, unique=True)
    total_points = Column(Integer, default=0)
    level = Column(Integer, default=1)
    prices_submitted = Column(Integer, default=0)
    products_added = Column(Integer, default=0)
    lists_created = Column(Integer, default=0)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

    user = relationship("User", backref="score")
