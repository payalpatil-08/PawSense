
# Pydantic schemas for the PawSense Dashboard API.
# These schemas define the structure of dashboard data
# returned by the FastAPI backend.

from pydantic import BaseModel, ConfigDict
from datetime import date, datetime
from typing import Optional, List


# -----------------------------
# 1. Pet Profile
# -----------------------------

class DashboardPetProfile(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    pet_id: int
    name: str
    species: str
    breed: Optional[str] = None
    sex: Optional[str] = None
    date_of_birth: Optional[date] = None
    weight_kg: Optional[float] = None


# -----------------------------
# 2. Collar Information
# -----------------------------

class DashboardCollarInfo(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    device_id: int
    device_name: Optional[str] = None
    device_serial_number: Optional[str] = None
    firmware_version: Optional[str] = None
    device_status: Optional[str] = None


# -----------------------------
# 3. Latest Health Reading
# -----------------------------

class DashboardHealthInfo(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    heart_rate: Optional[int] = None
    spo2: Optional[float] = None
    air_quality_value: Optional[float] = None
    recorded_at: Optional[datetime] = None


# -----------------------------
# 4. Latest Activity Information
# -----------------------------

class DashboardActivityInfo(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    activity_type: Optional[str] = None
    movement_value: Optional[float] = None
    activity_duration_seconds: Optional[int] = None
    recorded_at: Optional[datetime] = None


# -----------------------------
# 5. Vaccination Information
# -----------------------------

class DashboardVaccinationInfo(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    vaccination_id: int
    vaccine_name: str
    administered_on: date
    next_due_on: Optional[date] = None
    veterinarian: Optional[str] = None
    notes: Optional[str] = None


# -----------------------------
# 6. Dashboard Information for One Pet
# -----------------------------

class PetDashboardResponse(BaseModel):
    pet: DashboardPetProfile

    collar: Optional[DashboardCollarInfo] = None

    latest_health: Optional[DashboardHealthInfo] = None

    latest_activity: Optional[DashboardActivityInfo] = None

    vaccinations: List[DashboardVaccinationInfo] = []


# -----------------------------
# 7. Complete Dashboard Response
# -----------------------------

class DashboardResponse(BaseModel):
    pets: List[PetDashboardResponse] = []
