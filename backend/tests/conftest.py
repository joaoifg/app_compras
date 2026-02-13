import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from uuid import uuid4
from datetime import datetime

from app.database import Base, get_db
from app.api.deps import get_current_user_id, get_current_user
from app.config import settings
from app.models.user import User
from app.models.product import Product
from app.models.supermarket import Supermarket
from app.models.price import Price
from app.models.shopping_list import ShoppingList, shopping_list_items
from app.models import user_score, badge, notification_token  # noqa: ensure all models registered

# In-memory SQLite for tests
SQLALCHEMY_DATABASE_URL = "sqlite:///./test.db"

engine = create_engine(
    SQLALCHEMY_DATABASE_URL,
    connect_args={"check_same_thread": False},
)
TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

MOCK_USER_ID = "test-firebase-uid-12345"


def override_get_db():
    db = TestingSessionLocal()
    try:
        yield db
    finally:
        db.close()


async def override_get_current_user_id() -> str:
    return MOCK_USER_ID


async def override_get_current_user():
    db = TestingSessionLocal()
    try:
        user = db.query(User).filter(User.id == MOCK_USER_ID).first()
        if user:
            return user
        # Return a default user if none found (should not happen if fixtures are used)
        raise Exception("Test user not found in database")
    finally:
        db.close()


@pytest.fixture(scope="function", autouse=True)
def setup_database():
    """Create all tables before each test, drop after."""
    Base.metadata.create_all(bind=engine)
    yield
    Base.metadata.drop_all(bind=engine)


@pytest.fixture(scope="function")
def db_session():
    """Provide a transactional database session for tests."""
    session = TestingSessionLocal()
    try:
        yield session
    finally:
        session.close()


@pytest.fixture(scope="function")
def client():
    """Create a test client with dependency overrides."""
    # Import app here to avoid triggering Firebase initialization at module level
    from app.main import app

    app.dependency_overrides[get_db] = override_get_db
    app.dependency_overrides[get_current_user_id] = override_get_current_user_id
    app.dependency_overrides[get_current_user] = override_get_current_user

    with TestClient(app) as c:
        yield c

    app.dependency_overrides.clear()


@pytest.fixture(scope="function")
def test_user(db_session):
    """Create and return a test user in the database."""
    user = User(
        id=MOCK_USER_ID,
        email="testuser@example.com",
        name="Test User",
        cpf="12345678901",
        city="Sao Paulo",
        is_active=True,
        created_at=datetime.utcnow(),
    )
    db_session.add(user)
    db_session.commit()
    db_session.refresh(user)
    return user


@pytest.fixture(scope="function")
def test_product(db_session):
    """Create and return a test product in the database."""
    product = Product(
        id=str(uuid4()),
        name="Arroz Integral 1kg",
        barcode="7891234567890",
        brand="Marca Teste",
        category="Graos",
        created_at=datetime.utcnow(),
    )
    db_session.add(product)
    db_session.commit()
    db_session.refresh(product)
    return product


@pytest.fixture(scope="function")
def test_supermarket(db_session):
    """Create and return a test supermarket in the database."""
    supermarket = Supermarket(
        id=str(uuid4()),
        name="Supermercado Teste",
        city="Sao Paulo",
        latitude=-23.5505,
        longitude=-46.6333,
    )
    db_session.add(supermarket)
    db_session.commit()
    db_session.refresh(supermarket)
    return supermarket
