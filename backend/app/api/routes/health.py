from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from sqlalchemy import text
from app.core.database import get_db

router = APIRouter()

@router.get("/health")
def health_check():
    return {
        "status": "online",
        "service": "Road Integrity Suite",
        "version": "1.0.0"
    }

@router.get("/health/db")
def db_health_check(db: Session = Depends(get_db)):
    try:
        db.execute(text("SELECT 1"))
        return {
            "status": "connected",
            "database": "PostGIS online"
        }
    except Exception as e:
        return {
            "status": "error",
            "detail": str(e)
        }