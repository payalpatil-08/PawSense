
# Import Pydantic tools for request validation and response formatting
from pydantic import BaseModel, ConfigDict, Field

# Import datetime for recording date and time
from datetime import datetime

# Import Optional to allow fields to be empty
from typing import Optional


# Schema used when creating a new activity record
class ActivityRecordCreate(BaseModel):

    # ID of the collar device
    device_id: int

    # Type of activity performed by the dog
    activity_type: Optional[str] = None

    # Movement measurement
    movement_value: Optional[float] = Field(default=None, ge=0)

    # Activity duration in seconds
    activity_duration_seconds: Optional[int] = Field(default=None, ge=0)

    # Date and time of the activity
    # If not provided, we will assign the current time in the API
    recorded_at: Optional[datetime] = None


# Schema used when sending activity records back to the application
class ActivityRecordResponse(BaseModel):

    # Allows Pydantic to read data directly from SQLAlchemy models
    model_config = ConfigDict(from_attributes=True)

    activity_id: int
    device_id: int
    activity_type: Optional[str] = None
    movement_value: Optional[float] = None
    activity_duration_seconds: Optional[int] = None
    recorded_at: Optional[datetime] = None
