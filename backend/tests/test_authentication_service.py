
from types import SimpleNamespace
from unittest.mock import MagicMock

import pytest

import app.services.authentication_service as auth_service


@pytest.fixture
def db():
    return MagicMock()


@pytest.fixture
def user():
    credential = SimpleNamespace(
        password_hash="hashed_password"
    )

    return SimpleNamespace(
        id=1,
        email="test@example.com",
        is_active=True,
        user_credential=credential,
    )


@pytest.fixture
def setup_authentication(monkeypatch, user):
    """
    Configura los repositorios y funciones de seguridad
    para que podamos probar el servicio sin una DB real.
    """
    get_by_email = MagicMock(return_value=user)
    update_credential = MagicMock()

    monkeypatch.setattr(
        auth_service.user_repository,
        "get_by_email",
        get_by_email,
    )

    monkeypatch.setattr(
        auth_service.credential_repository,
        "update",
        update_credential,
    )

    monkeypatch.setattr(
        auth_service,
        "verify_password",
        MagicMock(return_value=True),
    )

    monkeypatch.setattr(
        auth_service,
        "password_needs_rehash",
        MagicMock(return_value=False),
    )

    monkeypatch.setattr(
        auth_service,
        "hash_password",
        MagicMock(return_value="new_hashed_password"),
    )

    return {
        "get_by_email": get_by_email,
        "update_credential": update_credential,
    }


def test_authenticate_user_user_not_found(db, setup_authentication):
    setup_authentication["get_by_email"].return_value = None

    with pytest.raises(auth_service.AuthenticationError):
        auth_service.authenticate_user(
            db,
            "missing@example.com",
            "password123",
        )


def test_authenticate_user_without_credential(
    db,
    user,
    setup_authentication,
):
    user.user_credential = None

    with pytest.raises(auth_service.AuthenticationError):
        auth_service.authenticate_user(
            db,
            user.email,
            "password123",
        )


def test_authenticate_user_wrong_password(
    db,
    user,
    setup_authentication,
    monkeypatch,
):
    monkeypatch.setattr(
        auth_service,
        "verify_password",
        MagicMock(return_value=False),
    )

    with pytest.raises(auth_service.AuthenticationError):
        auth_service.authenticate_user(
            db,
            user.email,
            "wrong_password",
        )


def test_authenticate_user_inactive(
    db,
    user,
    setup_authentication,
):
    user.is_active = False

    with pytest.raises(auth_service.AuthenticationError):
        auth_service.authenticate_user(
            db,
            user.email,
            "password123",
        )


def test_authenticate_user_success(
    db,
    user,
    setup_authentication,
):
    authenticated_user = auth_service.authenticate_user(
        db,
        user.email,
        "password123",
    )

    assert authenticated_user is user


def test_authenticate_user_rehashes_password(
    db,
    user,
    setup_authentication,
    monkeypatch,
):
    monkeypatch.setattr(
        auth_service,
        "password_needs_rehash",
        MagicMock(return_value=True),
    )

    monkeypatch.setattr(
        auth_service,
        "hash_password",
        MagicMock(return_value="updated_hash"),
    )

    authenticated_user = auth_service.authenticate_user(
        db,
        user.email,
        "password123",
    )

    assert authenticated_user is user
    assert user.user_credential.password_hash == "updated_hash"

    setup_authentication["update_credential"].assert_called_once_with(
        db,
        user.user_credential,
    )
