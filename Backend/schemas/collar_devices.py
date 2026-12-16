
# Import Pydantic tools for request validation and response conversion
from pydantic import BaseModel, ConfigDict
from datetime import datetime
from typing import Optional


# Data required when registering a new collar device
class CollarDeviceCreate(BaseModel):

    device_name: str
    device_serial_number: str
    firmware_version: Optional[str] = None
    device_status: Optional[str] = "Inactive"


# Data allowed when updating an existing collar device
class CollarDeviceUpdate(BaseModel):

    device_name: Optional[str] = None
    device_serial_number: Optional[str] = None
    firmware_version: Optional[str] = None
    device_status: Optional[str] = None


# Data returned to the application after an API request
class CollarDeviceResponse(BaseModel):

    # Allows Pydantic to read data directly from SQLAlchemy models
    model_config = ConfigDict(from_attributes=True)

    device_id: int
    pet_id: int
    device_name: str
    device_serial_number: str
    firmware_version: Optional[str] = None
    device_status: Optional[str] = None
    assigned_at: Optional[datetime] = None
    created_at: Optional[datetime] = None
