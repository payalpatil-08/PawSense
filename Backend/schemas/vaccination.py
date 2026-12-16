
from pydantic import BaseModel, ConfigDict
from datetime import date, datetime
from typing import Optional


# Schema for adding a new vaccination
class VaccinationCreate(BaseModel):
    vaccine_name: str
    administered_on: date
    next_due_on: Optional[date] = None
    veterinarian: Optional[str] = None
    notes: Optional[str] = None


# Schema for updating vaccination details
class VaccinationUpdate(BaseModel):
    vaccine_name: Optional[str] = None
    administered_on: Optional[date] = None
    next_due_on: Optional[date] = None
    veterinarian: Optional[str] = None
    notes: Optional[str] = None


# Schema for returning vaccination details
class VaccinationResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    vaccination_id: int
    pet_id: int
    vaccine_name: str
    administered_on: date
    next_due_on: Optional[date] = None
    veterinarian: Optional[str] = None
    notes: Optional[str] = None
    created_at: Optional[datetime] = None
