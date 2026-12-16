
# Import Pydantic tools for defining and validating API data
from pydantic import BaseModel, ConfigDict, Field

# Import date and time support
from datetime import datetime

# Import Optional for fields that may be empty
from typing import Optional


# Schema for adding a new health record
class HealthRecordCreate(BaseModel):

    # Collar device that collected the readings
    device_id: int

    # Heart rate in BPM; must be positive when provided
    heart_rate: Optional[int] = Field(default=None, gt=0)

    # Blood oxygen percentage; valid range is 0 to 100
    spo2: Optional[float] = Field(default=None, ge=0, le=100)

    # Air-quality sensor reading
    air_quality_value: Optional[float] = Field(default=None, ge=0)

    # Date and time when the readings were collected
    recorded_at: Optional[datetime] = None


# Schema for sending health record details to the app
class HealthRecordResponse(BaseModel):

    # Allow Pydantic to read data directly from SQLAlchemy models
    model_config = ConfigDict(from_attributes=True)

    record_id: int
    device_id: int
    heart_rate: Optional[int] = None
    spo2: Optional[float] = None
    air_quality_value: Optional[float] = None
    recorded_at: Optional[datetime] = None
