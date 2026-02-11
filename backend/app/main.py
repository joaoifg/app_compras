from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from .config import settings
from .database import engine, Base
from .utils.firebase_admin import initialize_firebase
from .api.routes import auth, products, prices, supermarkets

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
