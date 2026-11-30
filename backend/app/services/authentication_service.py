from sqlalchemy.orm import Session

from app.models.user_model import User
from app.repositories.user_repository import UserRepository
from app.security.password_hasher import(
    verify_password,
    password_needs_rehash,
    hash_password
)
from app.repositories.user_credential_repository import UserCredentialRepository


class AuthenticationError(Exception):
    pass

user_repository = UserRepository()
credential_repository = UserCredentialRepository()

def authenticate_user(db: Session, email: str, password: str) -> User:
    
    user = user_repository.get_by_email(db, email)
    
    if user is None:
        raise AuthenticationError("Credenciales inválidas")
    
    if not user.is_active:
        raise AuthenticationError("Credenciales inválidas")
    
    credential = user.user_credential

    if credential is None:
        raise AuthenticationError("Credenciales inválidas")
    
    if not verify_password(password, credential.password_hash):
        raise AuthenticationError("Credenciales inválidas")
    
    if password_needs_rehash(credential.password_hash):
        new_password_hash = hash_password(password)
        credential.password_hash = new_password_hash
        
        credential_repository.update(db, credential)

    return user