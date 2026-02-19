from sqlalchemy import Column, String, Integer, DateTime
from datetime import datetime
from uuid import uuid4
from ..database import Base


class RegionFetchLog(Base):
    __tablename__ = "region_fetch_logs"

    id = Column(String, primary_key=True, default=lambda: str(uuid4()))
    region_key = Column(String, unique=True, nullable=False, index=True)
    fetch_type = Column(String, nullable=False)  # "city" ou "coords"
    results_count = Column(Integer, default=0)
    fetched_at = Column(DateTime, default=datetime.utcnow)
