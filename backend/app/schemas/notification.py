from pydantic import BaseModel
from typing import Optional


class RegisterTokenRequest(BaseModel):
    token: str
    platform: str  # 'android' or 'ios'


class SendNotificationRequest(BaseModel):
    user_id: str
    title: str
    body: str
    data: Optional[dict] = None


class NotificationResponse(BaseModel):
    success: bool
    message: str
