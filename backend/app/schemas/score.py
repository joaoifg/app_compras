from pydantic import BaseModel
from datetime import datetime
from typing import List, Optional


class AddPointsRequest(BaseModel):
    points: int
    reason: str


class BadgeResponse(BaseModel):
    id: str
    name: str
    description: str
    icon: str
    required_points: int


class UserBadgeResponse(BaseModel):
    badge: BadgeResponse
    earned_at: datetime


class UserScoreResponse(BaseModel):
    user_id: str
    user_name: str
    total_points: int
    level: int
    prices_submitted: int
    products_added: int
    lists_created: int
    badges: List[UserBadgeResponse] = []


class LeaderboardEntry(BaseModel):
    rank: int
    user_id: str
    user_name: str
    total_points: int
    level: int
