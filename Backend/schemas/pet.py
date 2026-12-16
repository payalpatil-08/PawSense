
from pydantic import BaseModel, ConfigDict, Field
from datetime import date, datetime
from typing import Optional


# Schema for creating a new pet
class PetCreate(BaseModel):
    name: str
    species: str = "Dog"
    breed: Optional[str] = None
    sex: Optional[str] = None
    date_of_birth: Optional[date] = None
    weight_kg: Optional[float] = Field(default=None, gt=0)


# Schema for updating existing pet details
class PetUpdate(BaseModel):
    name: Optional[str] = None
    species: Optional[str] = None
    breed: Optional[str] = None
    sex: Optional[str] = None
    date_of_birth: Optional[date] = None
    weight_kg: Optional[float] = Field(default=None, gt=0)


# Schema for returning pet details
class PetResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    pet_id: int
    owner_id: int
    name: str
    species: str
    breed: Optional[str] = None
    sex: Optional[str] = None
    date_of_birth: Optional[date] = None
    weight_kg: Optional[float] = None
    created_at: Optional[datetime] = None
