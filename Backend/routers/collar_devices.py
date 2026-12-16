
# Import FastAPI tools for creating API endpoints
from fastapi import APIRouter, Depends, HTTPException, status

# Import SQLAlchemy database session
from sqlalchemy.orm import Session

# Import database connection dependency
from database.database import get_db

# Import database models
from models.collar_devices import CollarDevice
from models.pet import Pet
from models.user import User

# Import request and response schemas
from schemas.collar_devices import (
    CollarDeviceCreate,
    CollarDeviceUpdate,
    CollarDeviceResponse
)

# Import authentication dependency
from core.dependencies import get_current_user


# Create router for Collar Device APIs
router = APIRouter(
    prefix="/collar-devices",
    tags=["Collar Devices"]
)


# --------------------------------------------------
# 1. REGISTER A NEW COLLAR DEVICE
# --------------------------------------------------

@router.post(
    "/",
    response_model=CollarDeviceResponse,
    status_code=status.HTTP_201_CREATED
)
def create_collar_device(
    pet_id: int,
    device_data: CollarDeviceCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):

    # Check whether the pet belongs to the logged-in user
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

    # Check whether this pet already has a collar
    existing_device = (
        db.query(CollarDevice)
        .filter(CollarDevice.pet_id == pet_id)
        .first()
    )

    if existing_device:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="This pet already has a collar device"
        )

    # Create a new collar device record
    new_device = CollarDevice(
        pet_id=pet_id,
        device_name=device_data.device_name,
        device_serial_number=device_data.device_serial_number,
        firmware_version=device_data.firmware_version,
        device_status=device_data.device_status
    )

    # Save the new device in PostgreSQL
    db.add(new_device)
    db.commit()
    db.refresh(new_device)

    return new_device


# --------------------------------------------------
# 2. GET THE COLLAR DEVICE ASSIGNED TO A PET
# --------------------------------------------------

@router.get(
    "/pet/{pet_id}",
    response_model=CollarDeviceResponse
)
def get_pet_collar_device(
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

    if device is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Collar device not found"
        )

    return device


# --------------------------------------------------
# 3. UPDATE COLLAR DEVICE DETAILS
# --------------------------------------------------

@router.put(
    "/{device_id}",
    response_model=CollarDeviceResponse
)
def update_collar_device(
    device_id: int,
    device_data: CollarDeviceUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):

    # Find the device and verify its pet belongs to the logged-in user
    device = (
        db.query(CollarDevice)
        .join(Pet, CollarDevice.pet_id == Pet.pet_id)
        .filter(
            CollarDevice.device_id == device_id,
            Pet.owner_id == current_user.user_id
        )
        .first()
    )

    if device is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Collar device not found"
        )

    # Get only the fields supplied in the request
    update_data = device_data.model_dump(exclude_unset=True)

    # Apply the requested changes
    for field, value in update_data.items():
        setattr(device, field, value)

    # Save the updated information
    db.commit()
    db.refresh(device)

    return device


# --------------------------------------------------
# 4. DELETE A COLLAR DEVICE
# --------------------------------------------------

@router.delete(
    "/{device_id}",
    status_code=status.HTTP_204_NO_CONTENT
)
def delete_collar_device(
    device_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):

    # Find the device and verify ownership through its pet
    device = (
        db.query(CollarDevice)
        .join(Pet, CollarDevice.pet_id == Pet.pet_id)
        .filter(
            CollarDevice.device_id == device_id,
            Pet.owner_id == current_user.user_id
        )
        .first()
    )

    if device is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Collar device not found"
        )

    # Delete the collar device record
    db.delete(device)
    db.commit()

    return None
