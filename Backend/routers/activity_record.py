
# Import FastAPI tools
from fastapi import APIRouter, Depends, HTTPException, status

# Import SQLAlchemy database session
from sqlalchemy.orm import Session

# Import database connection dependency
from database.database import get_db

# Import database models
from models.activity_record import ActivityRecord
from models.collar_devices import CollarDevice
from models.pet import Pet

# Import request and response schemas
from schemas.activity_record import (
    ActivityRecordCreate,
    ActivityRecordResponse
)

# Import authentication dependency
from core.dependencies import get_current_user

# Import User model
from models.user import User

# Import datetime for the default recording time
from datetime import datetime, timezone


# Create the Activity Records API router
router = APIRouter(
    prefix="/activity-records",
    tags=["Activity Records"]
)


# --------------------------------------------------
# POST: Create a new activity record
# --------------------------------------------------

@router.post(
    "/",
    response_model=ActivityRecordResponse,
    status_code=status.HTTP_201_CREATED
)
def create_activity_record(
    activity_data: ActivityRecordCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):

    # Find the collar device and verify that it belongs
    # to a pet owned by the currently logged-in user.
    device = (
        db.query(CollarDevice)
        .join(Pet, CollarDevice.pet_id == Pet.pet_id)
        .filter(
            CollarDevice.device_id == activity_data.device_id,
            Pet.owner_id == current_user.user_id
        )
        .first()
    )

    # Stop if the device does not belong to this user
    if device is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Collar device not found"
        )

    # Create a new activity record
    new_record = ActivityRecord(
        device_id=activity_data.device_id,
        activity_type=activity_data.activity_type,
        movement_value=activity_data.movement_value,
        activity_duration_seconds=activity_data.activity_duration_seconds,

        # Use the supplied timestamp or current UTC time
        recorded_at=activity_data.recorded_at or datetime.now(timezone.utc)
    )

    # Save the record in PostgreSQL
    db.add(new_record)
    db.commit()
    db.refresh(new_record)

    return new_record


# --------------------------------------------------
# GET: Retrieve activity records for a particular pet
# --------------------------------------------------

@router.get(
    "/pet/{pet_id}",
    response_model=list[ActivityRecordResponse]
)
def get_pet_activity_records(
    pet_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):

    # Verify that the pet belongs to the logged-in user
    pet = (
        db.query(Pet)
        .filter(
            Pet.pet_id == pet_id,
            Pet.owner_id == current_user.user_id
        )
        .first()
    )

    # Stop if the pet does not belong to this user
    if pet is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Pet not found"
        )

    # Find the collar assigned to this pet
    device = (
        db.query(CollarDevice)
        .filter(CollarDevice.pet_id == pet_id)
        .first()
    )

    # Return an empty list if no collar is assigned
    if device is None:
        return []

    # Retrieve activity records, newest first
    records = (
        db.query(ActivityRecord)
        .filter(ActivityRecord.device_id == device.device_id)
        .order_by(ActivityRecord.recorded_at.desc())
        .all()
    )

    return records
