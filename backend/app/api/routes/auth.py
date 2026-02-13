from fastapi import APIRouter, Depends, HTTPException, Header, status
from sqlalchemy.orm import Session
from uuid import uuid4

from ...database import get_db
from ...schemas.user import UserCreate, UserResponse
from ...models.user import User
from ...utils.firebase_admin import verify_firebase_token
from ..deps import get_current_user

router = APIRouter(prefix="/auth")


@router.post("/register", response_model=UserResponse, status_code=status.HTTP_201_CREATED)
async def register(
    user_data: UserCreate,
    authorization: str = Header(...),
    db: Session = Depends(get_db)
):
    """Register a new user after Firebase authentication"""
    # Verify Firebase token
    decoded_token = verify_firebase_token(authorization)
    uid = decoded_token['uid']

    # Check if user already exists
    existing_user = db.query(User).filter(User.id == uid).first()
    if existing_user:
        return existing_user

    # Create new user
    new_user = User(
        id=uid,
        email=user_data.email,
        name=user_data.name,
        cpf=user_data.cpf,
        city=user_data.city
    )

    db.add(new_user)
    db.commit()
    db.refresh(new_user)

    return new_user


@router.get("/me", response_model=UserResponse)
async def get_current_user_info(
    current_user: User = Depends(get_current_user)
):
    """Get current user information"""
    return current_user


@router.put("/me", response_model=UserResponse)
async def update_current_user(
    user_data: UserCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """Update current user information"""
    # Re-fetch the user in the current db session to avoid detached instance issues
    user = db.query(User).filter(User.id == current_user.id).first()
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    user.name = user_data.name
    user.city = user_data.city
    user.cpf = user_data.cpf

    db.commit()
    db.refresh(user)

    return user
