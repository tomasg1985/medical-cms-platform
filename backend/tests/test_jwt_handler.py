from datetime import datetime, timedelta, timezone

import jwt

from app.config.settings import settings
from app.security.jwt_handler import (
    create_access_token,
    decode_access_token,
)


def test_create_and_decode_access_token():
    token = create_access_token(user_id=1)

    payload = decode_access_token(token)

    assert payload is not None
    assert payload["sub"] == "1"
    assert "iat" in payload
    assert "exp" in payload


def test_decode_invalid_token():
    token = create_access_token(user_id=1)

    invalid_token = token[:-1] + (
        "a" if token[-1] != "a" else "b"
    )

    payload = decode_access_token(invalid_token)

    assert payload is None


def test_decode_expired_token():
    now = datetime.now(timezone.utc)

    payload = {
        "sub": "1",
        "iat": now - timedelta(minutes=10),
        "exp": now - timedelta(minutes=5),
    }

    expired_token = jwt.encode(
        payload,
        settings.jwt_secret_key,
        algorithm=settings.jwt_algorithm,
    )

    decoded_payload = decode_access_token(expired_token)

    assert decoded_payload is None