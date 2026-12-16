
# Import FastAPI tools
from fastapi import APIRouter, Depends

# Import SQLAlchemy database session
from sqlalchemy.orm import Session

# Import database connection
from database.database import get_db

# Import database models
from models.pet import Pet
from models.user import User
from models.collar_devices import CollarDevice
from models.health_record import HealthRecord
from models.activity_record import ActivityRecord
from models.vaccination import Vaccination

# Import Dashboard response schemas
from schemas.dashboard import (
    DashboardResponse,
    PetDashboardResponse
)

# Import authentication dependency
from core.dependencies import get_current_user


# Create Dashboard API router
router = APIRouter(
    prefix="/dashboard",
    tags=["Dashboard"]
)


# --------------------------------------------------
# GET: Retrieve complete Dashboard information
# --------------------------------------------------

@router.get(
    "/",
    response_model=DashboardResponse
)
def get_dashboard(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):

    # Retrieve all pets belonging to the logged-in user
    pets = (
        db.query(Pet)
        .filter(Pet.owner_id == current_user.user_id)
        .all()
    )

    # Store Dashboard information for every pet
    dashboard_pets = []

    # Process each pet individually
    for pet in pets:

        # Find the collar assigned to this pet
        collar = (
            db.query(CollarDevice)
            .filter(CollarDevice.pet_id == pet.pet_id)
            .first()
        )

        # Default values when no collar or readings exist
        latest_health = None
        latest_activity = None

        # Retrieve the latest health reading if a collar exists
        if collar is not None:
            latest_health = (
                db.query(HealthRecord)
                .filter(
                    HealthRecord.device_id == collar.device_id
                )
                .order_by(HealthRecord.recorded_at.desc())
                .first()
            )

            # Retrieve the latest activity record
            latest_activity = (
                db.query(ActivityRecord)
                .filter(
                    ActivityRecord.device_id == collar.device_id
                )
                .order_by(ActivityRecord.recorded_at.desc())
                .first()
            )

        # Retrieve vaccination records for this pet
        vaccinations = (
            db.query(Vaccination)
            .filter(Vaccination.pet_id == pet.pet_id)
            .order_by(Vaccination.administered_on.desc())
            .all()
        )

        # Combine all information for this pet
        pet_dashboard = PetDashboardResponse(
            pet=pet,
            collar=collar,
            latest_health=latest_health,
            latest_activity=latest_activity,
            vaccinations=vaccinations
        )

        dashboard_pets.append(pet_dashboard)

    # Return the complete Dashboard response
    return DashboardResponse(pets=dashboard_pets)

