
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.database import get_db
from app.schemas.auth_schema import LoginRequest, LoginResponse, CurrentUserResponse
from app.services.authentication_service import (
    authenticate_user,
    AuthenticationError,
)
from app.models.user_model import User
from app.security.jwt_handler import create_access_token
from app.security.dependencies import get_current_user


router = APIRouter(
    prefix="/auth",
    tags=["Authentication"],
)


@router.post(
    "/login",
    response_model=LoginResponse,
)
def login(
    login_data: LoginRequest,
    db: Session = Depends(get_db),
):
    try:
        user = authenticate_user(
            db=db,
            email=login_data.email,
            password=login_data.password,
        )

    except AuthenticationError:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Credenciales inválidas",
            headers={"WWW-Authenticate": "Bearer"},
        )

    access_token = create_access_token(user_id=user.id)

    return LoginResponse(
        access_token=access_token,
        token_type="bearer",
    )


@router.get("/me", response_model=CurrentUserResponse)
def get_authenticated_user(
    current_user: User = Depends(get_current_user),
):
    return current_user
