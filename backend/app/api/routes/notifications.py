from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from uuid import uuid4
from datetime import datetime

from ...database import get_db
from ...schemas.notification import (
    RegisterTokenRequest,
    SendNotificationRequest,
    NotificationResponse,
)
from ...models.notification_token import NotificationToken
from ..deps import get_current_user_id

router = APIRouter(prefix="/notifications")


@router.post("/register-token", response_model=NotificationResponse)
async def register_token(
    data: RegisterTokenRequest,
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db),
):
    """Register a device token for push notifications."""
    existing = (
        db.query(NotificationToken)
        .filter(NotificationToken.token == data.token)
        .first()
    )

    if existing:
        existing.user_id = user_id
        existing.platform = data.platform
        existing.updated_at = datetime.utcnow()
    else:
        token = NotificationToken(
            id=str(uuid4()),
            user_id=user_id,
            token=data.token,
            platform=data.platform,
        )
        db.add(token)

    db.commit()
    return NotificationResponse(success=True, message="Token registrado com sucesso")


@router.post("/send", response_model=NotificationResponse)
async def send_notification(
    data: SendNotificationRequest,
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db),
):
    """Send a push notification to a user (placeholder - requires Firebase Admin SDK integration)."""
    tokens = (
        db.query(NotificationToken)
        .filter(NotificationToken.user_id == data.user_id)
        .all()
    )

    if not tokens:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Nenhum token encontrado para este usuário",
        )

    # In production, use firebase_admin.messaging to send actual notifications
    # For now, return success as placeholder
    return NotificationResponse(
        success=True,
        message=f"Notificação enviada para {len(tokens)} dispositivo(s)",
    )
