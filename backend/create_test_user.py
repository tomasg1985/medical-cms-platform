
from getpass import getpass

from sqlalchemy import select

from app.database import SessionLocal
from app.models.user_model import User
from app.models.user_credential_model import UserCredential
from app.security.password_hasher import hash_password


def create_test_user():
    email = input("Correo del usuario de prueba: ").strip().lower()

    password = getpass("Contraseña: ")
    password_confirmation = getpass("Confirmar contraseña: ")

    if not email:
        print("El correo es obligatorio.")
        return

    if not password:
        print("La contraseña es obligatoria.")
        return

    if password != password_confirmation:
        print("Las contraseñas no coinciden.")
        return

    db = SessionLocal()

    try:
        existing_user = db.scalar(
            select(User).where(User.email == email)
        )

        if existing_user:
            print("Ya existe un usuario con ese correo.")
            return

        user = User(
            email=email,
            is_active=True,
        )

        db.add(user)
        db.flush()

        credential = UserCredential(
            user_id=user.id,
            password_hash=hash_password(password),
        )

        db.add(credential)
        db.commit()

        print("\nUsuario de prueba creado correctamente.")
        print(f"ID: {user.id}")
        print(f"Correo: {user.email}")

    except Exception:
        db.rollback()
        print("No se pudo crear el usuario. Se revirtieron los cambios.")
        raise

    finally:
        db.close()


if __name__ == "__main__":
    create_test_user()
