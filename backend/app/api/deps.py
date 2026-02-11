from fastapi import Header, HTTPException, Depends, status
from sqlalchemy.orm import Session
from ..database import get_db
from ..utils.firebase_admin import verify_firebase_token
from ..models.user import User


async def get_current_user_id(authorization: str = Header(None)) -> str:
    """Get current user ID from Firebase token"""
    if not authorization:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Authorization header is required"
        )

    decoded_token = verify_firebase_token(authorization)
    return decoded_token['uid']


async def get_current_user(
    user_id: str = Depends(get_current_user_id),
    db: Session = Depends(get_db)
) -> User:
    """Get current user from database"""
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User not found"
        )
    return user
