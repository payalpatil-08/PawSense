
# Import FastAPI tools
from fastapi import APIRouter, Depends, status, HTTPException

# Import SQLAlchemy database session
from sqlalchemy.orm import Session

# Import database connection
from database.database import get_db

# Import database models
from models.pet import Pet
from models.user import User

# Import request and response schemas
from schemas.pet import PetCreate, PetUpdate, PetResponse

# Import JWT authentication dependency
from core.dependencies import get_current_user


# Create Pet API router
router = APIRouter(prefix="/pets", tags=["Pets"])


# --------------------------------------------------
# POST /pets/ - Create a new pet
# --------------------------------------------------

@router.post(
    "/",
    response_model=PetResponse,
    status_code=status.HTTP_201_CREATED
)
def create_pet(
    pet: PetCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    new_pet = Pet(
        owner_id=current_user.user_id,
        name=pet.name,
        species=pet.species,
        breed=pet.breed,
        sex=pet.sex,
        date_of_birth=pet.date_of_birth,
        weight_kg=pet.weight_kg
    )

    db.add(new_pet)
    db.commit()
    db.refresh(new_pet)

    return new_pet


# --------------------------------------------------
# GET /pets/ - Get all pets of the logged-in user
# --------------------------------------------------

@router.get(
    "/",
    response_model=list[PetResponse]
)
def get_my_pets(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    pets = (
        db.query(Pet)
        .filter(Pet.owner_id == current_user.user_id)
        .all()
    )

    return pets


# --------------------------------------------------
# PUT /pets/{pet_id} - Update an existing pet
# --------------------------------------------------

@router.put(
    "/{pet_id}",
    response_model=PetResponse
)
def update_pet(
    pet_id: int,
    pet_data: PetUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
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

    update_data = pet_data.model_dump(exclude_unset=True)

    for field, value in update_data.items():
        setattr(pet, field, value)

    db.commit()
    db.refresh(pet)

    return pet


# --------------------------------------------------
# DELETE /pets/{pet_id} - Delete a pet
# --------------------------------------------------

@router.delete(
    "/{pet_id}",
    status_code=status.HTTP_204_NO_CONTENT
)
def delete_pet(
    pet_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    # Find the pet and verify its ownership
    pet = (
        db.query(Pet)
        .filter(
            Pet.pet_id == pet_id,
            Pet.owner_id == current_user.user_id
        )
        .first()
    )

    # Check whether the pet exists
    if pet is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Pet not found"
        )

    # Delete the pet from PostgreSQL
    db.delete(pet)
    db.commit()

    return None
