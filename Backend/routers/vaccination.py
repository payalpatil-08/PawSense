
# Import FastAPI tools
from fastapi import APIRouter, Depends, HTTPException, status

# Import SQLAlchemy database session
from sqlalchemy.orm import Session

# Import database connection
from database.database import get_db

# Import database models
from models.vaccination import Vaccination
from models.pet import Pet
from models.user import User

# Import vaccination schemas
from schemas.vaccination import (
    VaccinationCreate,
    VaccinationUpdate,
    VaccinationResponse
)

# Import authentication dependency
from core.dependencies import get_current_user


# Create Vaccination API router
router = APIRouter(
    prefix="/vaccinations",
    tags=["Vaccinations"]
)


# --------------------------------------------------
# POST /vaccinations/ - Add a vaccination record
# --------------------------------------------------

@router.post(
    "/",
    response_model=VaccinationResponse,
    status_code=status.HTTP_201_CREATED
)
def create_vaccination(
    vaccination: VaccinationCreate,
    pet_id: int,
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

    # Create the vaccination record
    new_vaccination = Vaccination(
        pet_id=pet_id,
        vaccine_name=vaccination.vaccine_name,
        administered_on=vaccination.administered_on,
        next_due_on=vaccination.next_due_on,
        veterinarian=vaccination.veterinarian,
        notes=vaccination.notes
    )

    # Save the vaccination in PostgreSQL
    db.add(new_vaccination)
    db.commit()
    db.refresh(new_vaccination)

    return new_vaccination


# --------------------------------------------------
# GET /vaccinations/pet/{pet_id} - View vaccination history
# --------------------------------------------------

@router.get(
    "/pet/{pet_id}",
    response_model=list[VaccinationResponse]
)
def get_pet_vaccinations(
    pet_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    # Verify pet ownership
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

    # Fetch vaccination records for this pet
    vaccinations = (
        db.query(Vaccination)
        .filter(Vaccination.pet_id == pet_id)
        .all()
    )

    return vaccinations


# --------------------------------------------------
# PUT /vaccinations/{vaccination_id} - Update vaccination
# --------------------------------------------------

@router.put(
    "/{vaccination_id}",
    response_model=VaccinationResponse
)
def update_vaccination(
    vaccination_id: int,
    vaccination_data: VaccinationUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    # Find the vaccination belonging to the logged-in user's pet
    vaccination = (
        db.query(Vaccination)
        .join(Pet, Vaccination.pet_id == Pet.pet_id)
        .filter(
            Vaccination.vaccination_id == vaccination_id,
            Pet.owner_id == current_user.user_id
        )
        .first()
    )

    if vaccination is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Vaccination record not found"
        )

    # Get only the fields provided by the user
    update_data = vaccination_data.model_dump(exclude_unset=True)

    # Apply the updates
    for field, value in update_data.items():
        setattr(vaccination, field, value)

    # Save changes in PostgreSQL
    db.commit()
    db.refresh(vaccination)

    return vaccination


# --------------------------------------------------
# DELETE /vaccinations/{vaccination_id} - Delete vaccination
# --------------------------------------------------

@router.delete(
    "/{vaccination_id}",
    status_code=status.HTTP_204_NO_CONTENT
)
def delete_vaccination(
    vaccination_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    # Find the vaccination and verify pet ownership
    vaccination = (
        db.query(Vaccination)
        .join(Pet, Vaccination.pet_id == Pet.pet_id)
        .filter(
            Vaccination.vaccination_id == vaccination_id,
            Pet.owner_id == current_user.user_id
        )
        .first()
    )

    if vaccination is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Vaccination record not found"
        )

    # Delete the vaccination record
    db.delete(vaccination)
    db.commit()

    return None
