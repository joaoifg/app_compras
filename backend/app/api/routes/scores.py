from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session
from sqlalchemy import desc
from typing import List
from uuid import uuid4
from datetime import datetime

from ...database import get_db
from ...schemas.score import (
    AddPointsRequest,
    UserScoreResponse,
    LeaderboardEntry,
    UserBadgeResponse,
    BadgeResponse,
)
from ...models.user_score import UserScore
from ...models.badge import Badge, UserBadge
from ...models.user import User
from ..deps import get_current_user_id

router = APIRouter(prefix="/scores")


def _get_or_create_score(db: Session, user_id: str) -> UserScore:
    score = db.query(UserScore).filter(UserScore.user_id == user_id).first()
    if not score:
        score = UserScore(
            id=str(uuid4()),
            user_id=user_id,
            total_points=0,
            level=1,
            prices_submitted=0,
            products_added=0,
            lists_created=0,
        )
        db.add(score)
        db.commit()
        db.refresh(score)
    return score


def _calculate_level(points: int) -> int:
    if points < 100:
        return 1
    elif points < 300:
        return 2
    elif points < 600:
        return 3
    elif points < 1000:
        return 4
    elif points < 2000:
        return 5
    elif points < 5000:
        return 6
    elif points < 10000:
        return 7
    else:
        return 8 + (points - 10000) // 5000


def _build_score_response(db: Session, score: UserScore) -> UserScoreResponse:
    user = db.query(User).filter(User.id == score.user_id).first()
    user_name = user.name if user else "Usuário"

    user_badges = (
        db.query(UserBadge).filter(UserBadge.user_id == score.user_id).all()
    )
    badges = []
    for ub in user_badges:
        badge = db.query(Badge).filter(Badge.id == ub.badge_id).first()
        if badge:
            badges.append(
                UserBadgeResponse(
                    badge=BadgeResponse(
                        id=badge.id,
                        name=badge.name,
                        description=badge.description,
                        icon=badge.icon,
                        required_points=badge.required_points,
                    ),
                    earned_at=ub.earned_at,
                )
            )

    return UserScoreResponse(
        user_id=score.user_id,
        user_name=user_name,
        total_points=score.total_points,
        level=score.level,
        prices_submitted=score.prices_submitted,
        products_added=score.products_added,
        lists_created=score.lists_created,
        badges=badges,
    )


@router.get("/me", response_model=UserScoreResponse)
async def get_my_score(
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db),
):
    """Get current user's score and badges."""
    score = _get_or_create_score(db, user_id)
    return _build_score_response(db, score)


@router.get("/leaderboard", response_model=List[LeaderboardEntry])
async def get_leaderboard(
    limit: int = Query(10, ge=1, le=100),
    db: Session = Depends(get_db),
):
    """Get top users leaderboard."""
    scores = (
        db.query(UserScore)
        .order_by(desc(UserScore.total_points))
        .limit(limit)
        .all()
    )

    entries = []
    for rank, score in enumerate(scores, 1):
        user = db.query(User).filter(User.id == score.user_id).first()
        user_name = user.name if user else "Usuário"
        entries.append(
            LeaderboardEntry(
                rank=rank,
                user_id=score.user_id,
                user_name=user_name,
                total_points=score.total_points,
                level=score.level,
            )
        )

    return entries


@router.post("/add-points", response_model=UserScoreResponse)
async def add_points(
    data: AddPointsRequest,
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db),
):
    """Add points to current user's score."""
    score = _get_or_create_score(db, user_id)

    score.total_points += data.points
    score.level = _calculate_level(score.total_points)

    if data.reason == "price_submitted":
        score.prices_submitted += 1
    elif data.reason == "product_added":
        score.products_added += 1
    elif data.reason == "list_created":
        score.lists_created += 1

    score.updated_at = datetime.utcnow()

    # Check for new badges
    available_badges = (
        db.query(Badge)
        .filter(Badge.required_points <= score.total_points)
        .all()
    )
    existing_badge_ids = {
        ub.badge_id
        for ub in db.query(UserBadge).filter(UserBadge.user_id == user_id).all()
    }
    for badge in available_badges:
        if badge.id not in existing_badge_ids:
            db.add(
                UserBadge(
                    id=str(uuid4()),
                    user_id=user_id,
                    badge_id=badge.id,
                )
            )

    db.commit()
    db.refresh(score)
    return _build_score_response(db, score)
