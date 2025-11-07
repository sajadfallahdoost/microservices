from fastapi import FastAPI
from contextlib import asynccontextmanager
from app.api import orders
from app.admin import router as admin_router
from app.database import db_manager, rabbitmq_manager, redis_manager

@asynccontextmanager
async def lifespan(app: FastAPI):
    # Startup: Initialize connections
    try:
        rabbitmq_manager._connect()
        # Test Redis connection
        redis_manager.redis_client.ping()
    except Exception as e:
        # Log but don't fail - connections are lazy
        print(f"Warning: Some connections not ready at startup: {e}")
    yield
    # Shutdown: Close connections
    rabbitmq_manager.close()

app = FastAPI(
    title="Order Service",
    version="1.0.0",
    lifespan=lifespan
)

# Include routers
app.include_router(orders.router, prefix="/api/v1", tags=["orders"])
app.include_router(admin_router, prefix="/admin", tags=["admin"])

@app.get("/internal/health")
def health():
    return {"status": "ok"}

@app.get("/")
def root():
    return {"message": "Order Service API", "docs": "/docs"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8001)

