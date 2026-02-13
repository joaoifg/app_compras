from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from .config import settings
from .database import engine, Base
from .utils.firebase_admin import initialize_firebase
from .api.routes import auth, products, prices, supermarkets, shopping_lists, scores, notifications

# Import all models so Base.metadata knows about them
from .models import user, product, price, supermarket, shopping_list, user_score, badge, notification_token  # noqa

# Create all tables
Base.metadata.create_all(bind=engine)

# Initialize Firebase
initialize_firebase()

app = FastAPI(
    title=settings.PROJECT_NAME,
    version=settings.VERSION,
    description="API para o aplicativo EconomizaBR - Comparação de preços de supermercado"
)

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Configure properly in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(auth.router, prefix=settings.API_V1_STR, tags=["auth"])
app.include_router(products.router, prefix=settings.API_V1_STR, tags=["products"])
app.include_router(prices.router, prefix=settings.API_V1_STR, tags=["prices"])
app.include_router(supermarkets.router, prefix=settings.API_V1_STR, tags=["supermarkets"])
app.include_router(shopping_lists.router, prefix=settings.API_V1_STR, tags=["shopping-lists"])
app.include_router(scores.router, prefix=settings.API_V1_STR, tags=["scores"])
app.include_router(notifications.router, prefix=settings.API_V1_STR, tags=["notifications"])

@app.get("/")
async def root():
    return {
        "message": "EconomizaBR API",
        "version": settings.VERSION,
        "docs": "/docs"
    }

@app.get("/health")
async def health_check():
    return {"status": "healthy"}
