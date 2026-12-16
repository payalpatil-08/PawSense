
# Import FastAPI tools for creating API endpoints
from fastapi import APIRouter, Depends, HTTPException, status

# Import SQLAlchemy database session
from sqlalchemy.orm import Session

# Import database connection dependency
from database.database import get_db

# Import database models
from models.health_record import HealthRecord
from models.collar_devices import CollarDevice
from models.pet import Pet
from models.user import User

# Import request and response schemas
from schemas.health_record import (
    HealthRecordCreate,
    HealthRecordResponse
)

# Import authentication dependency
from core.dependencies import get_current_user


# Create router for Health Record APIs
router = APIRouter(
    prefix="/health-records",
    tags=["Health Records"]
)


# --------------------------------------------------
# 1. SAVE NEW HEALTH READINGS
# --------------------------------------------------

@router.post(
    "/",
    response_model=HealthRecordResponse,
    status_code=status.HTTP_201_CREATED
)
def create_health_record(
    health_data: HealthRecordCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):

    # Find the collar device and verify ownership through its pet
    device = (
        db.query(CollarDevice)
        .join(Pet, CollarDevice.pet_id == Pet.pet_id)
        .filter(
            CollarDevice.device_id == health_data.device_id,
            Pet.owner_id == current_user.user_id
        )
        .first()
    )

    if device is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Collar device not found"
        )

    # Create a new health record
    new_record = HealthRecord(
        device_id=health_data.device_id,
        heart_rate=health_data.heart_rate,
        spo2=health_data.spo2,
        air_quality_value=health_data.air_quality_value,
        recorded_at=health_data.recorded_at
    )

    # Save the health record in PostgreSQL
    db.add(new_record)
    db.commit()
    db.refresh(new_record)

    return new_record


# --------------------------------------------------
# 2. GET HEALTH RECORDS FOR A PET
# --------------------------------------------------

@router.get(
    "/pet/{pet_id}",
    response_model=list[HealthRecordResponse]
)
def get_pet_health_records(
    pet_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):

    # Find the pet and verify ownership
    pet = (
        db.query(Pet)
        .filter(
            Pet.pet_id == pet_id,
            Pet.owner_id == current_user.user_id
        )
        .first()
    )

    if pet is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Pet not found"
        )

    # Find the collar device assigned to this pet
    device = (
        db.query(CollarDevice)
        .filter(CollarDevice.pet_id == pet_id)
        .first()
    )

    if device is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Collar device not found"
        )

    # Retrieve all health records for this device
    records = (
        db.query(HealthRecord)
        .filter(HealthRecord.device_id == device.device_id)
        .order_by(HealthRecord.recorded_at.desc())
        .all()
    )

    return records
