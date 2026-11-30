from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models.user_credential_model import UserCredential


class UserCredentialRepository:

    def create(self, db: Session, credential: UserCredential) -> UserCredential: 
        try:
            db.add(credential)
            db.commit()
            db.refresh(credential)

            return credential

        except Exception:
            db.rollback()
            raise


    def get_by_user_id(self, db: Session, user_id: int) -> UserCredential | None:
        
        statement = select(UserCredential).where(UserCredential.user_id == user_id)
        result = db.execute(statement)
        user = result.scalar_one_or_none()
        
        return user


    def update(self, db: Session, credential: UserCredential) -> UserCredential:
        try:
            db.commit()
            db.refresh(credential)

            return credential
    
        except Exception:
            db.rollback()
            raise


    def delete(self, db: Session, credential: int) -> bool:
        
        try:
            db.delete(credential)
            db.commit()
            
            return True
        
        except Exception:
            db.rollback()
            raise