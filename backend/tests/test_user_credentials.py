
import pytest
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError

from app.models.user_model import User
from app.models.user_credential_model import UserCredential
from app.security.password_hasher import (
    hash_password,
    verify_password,
    password_needs_rehash,
)


def test_user_credential_persists_hash_and_relationship(db_session):
    password = "ClaveSegura_2026!"
    hashed_password = hash_password(password)

    user = User(
        email="credential_test@example.com",
        is_active=True,
        user_credential=UserCredential(
            password_hash=hashed_password
        ),
    )

    db_session.add(user)
    db_session.flush()

    user_id = user.id
    db_session.expire_all()

    stored_user = db_session.scalar(
        select(User).where(User.id == user_id)
    )

    stored_credential = db_session.scalar(
        select(UserCredential).where(
            UserCredential.user_id == user_id
        )
    )

    assert stored_user is not None
    assert stored_credential is not None

    assert stored_user.user_credential.id == stored_credential.id
    assert stored_credential.user.id == stored_user.id

    assert stored_credential.password_hash.startswith("$argon2id$")
    assert password not in stored_credential.password_hash
    assert verify_password(
        password,
        stored_credential.password_hash
    )


def test_user_cannot_have_two_credentials(db_session):
    user = User(
        email="unique_credential_test@example.com",
        is_active=True,
    )

    db_session.add(user)
    db_session.flush()

    first_credential = UserCredential(
        user_id=user.id,
        password_hash=hash_password("PrimeraClave_2026!"),
    )

    db_session.add(first_credential)
    db_session.flush()

    second_credential = UserCredential(
        user_id=user.id,
        password_hash=hash_password("SegundaClave_2026!"),
    )

    db_session.add(second_credential)

    with pytest.raises(IntegrityError):
        db_session.flush()

    db_session.rollback()


def test_password_hasher_verification_and_rehash():
    password = "ClaveSegura_2026!"
    hashed_password = hash_password(password)

    assert hashed_password.startswith("$argon2id$")
    assert password not in hashed_password

    assert verify_password(password, hashed_password)
    assert not verify_password("ClaveIncorrecta", hashed_password)

    assert not verify_password("cualquier_clave", "hash_invalido")

    assert password_needs_rehash(hashed_password) is False
