from sqlalchemy import Column, String, DateTime, ForeignKey, UniqueConstraint, Index
from sqlalchemy.orm import relationship
from datetime import datetime
from ..database import Base


class PriceVote(Base):
    __tablename__ = "price_votes"

    id = Column(String, primary_key=True)
    price_id = Column(String, ForeignKey("prices.id"), nullable=False)
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    vote = Column(String, nullable=False)  # "confirm" | "reject"
    created_at = Column(DateTime, default=datetime.utcnow)

    # Relationships
    price = relationship("Price", backref="votes")
    user = relationship("User")

    __table_args__ = (
        UniqueConstraint("price_id", "user_id", name="uq_price_user_vote"),
        Index("idx_price_vote_price_id", "price_id"),
        Index("idx_price_vote_user_id", "user_id"),
    )
