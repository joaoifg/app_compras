import logging
from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from slowapi import _rate_limit_exceeded_handler
from slowapi.errors import RateLimitExceeded
from sqlalchemy import text
from .config import settings
from .database import engine, Base, get_db
from .rate_limit import limiter
from .utils.firebase_admin import initialize_firebase
from .api.routes import auth, products, prices, supermarkets, shopping_lists, scores, notifications

# Import all models so Base.metadata knows about them
from .models import user, product, price, supermarket, shopping_list, user_score, badge, notification_token, price_vote  # noqa

logger = logging.getLogger(__name__)

# Create all tables
Base.metadata.create_all(bind=engine)

# Initialize Firebase
initialize_firebase()

app = FastAPI(
    title=settings.PROJECT_NAME,
    version=settings.VERSION,
    description="API para o aplicativo EconomizaBR - Comparação de preços de supermercado"
)

# Rate limiting
app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)

# CORS middleware — usa CORS_ORIGINS do .env
cors_origins = (
    ["*"]
    if settings.CORS_ORIGINS.strip() == "*"
    else [o.strip() for o in settings.CORS_ORIGINS.split(",") if o.strip()]
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=cors_origins,
    allow_credentials=True if settings.CORS_ORIGINS.strip() != "*" else False,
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


# ---------- Global error handler ----------
@app.exception_handler(Exception)
async def global_exception_handler(request: Request, exc: Exception):
    logger.error("Unhandled exception on %s %s: %s", request.method, request.url.path, exc, exc_info=True)
    return JSONResponse(
        status_code=500,
        content={"detail": "Internal server error"},
    )


@app.get("/")
async def root():
    return {
        "message": "EconomizaBR API",
        "version": settings.VERSION,
        "docs": "/docs"
    }


@app.get("/health")
async def health_check():
    """Health check com verificação de banco de dados."""
    try:
        with engine.connect() as conn:
            conn.execute(text("SELECT 1"))
        return {"status": "healthy", "database": "connected"}
    except Exception as e:
        logger.error("Health check failed: %s", e)
        return JSONResponse(
            status_code=503,
            content={"status": "unhealthy", "database": str(e)},
        )
