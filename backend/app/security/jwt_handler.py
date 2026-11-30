
from datetime import datetime, timedelta, timezone

import jwt

from app.config.settings import settings


def create_access_token(user_id: int) -> str:
    """
    Genera un token JWT para un usuario autenticado.
    """

    # Obtener la fecha y hora actual en UTC.
    now = datetime.now(timezone.utc)

    # Calcular cuándo vencerá el token.
    expires_at = now + timedelta(
        minutes=settings.access_token_expire_minutes
    )

    # Preparar los datos que contendrá el token.
    payload = {
        "sub": str(user_id),
        "iat": now,
        "exp": expires_at,
    }

    # Firmar y generar el JWT.
    token = jwt.encode(
        payload,
        settings.jwt_secret_key,
        algorithm=settings.jwt_algorithm,
    )

    return token


def decode_access_token(token: str) -> dict | None:
    """
    Verifica la firma y vigencia de un JWT.

    Devuelve el contenido del token si es válido.
    Devuelve None si el token es inválido o expiró.
    """

    try:
        payload = jwt.decode(
            token,
            settings.jwt_secret_key,
            algorithms=[settings.jwt_algorithm],
        )

        return payload

    except jwt.InvalidTokenError:
        return None
