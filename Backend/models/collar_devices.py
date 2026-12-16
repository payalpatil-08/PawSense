
# Import SQLAlchemy tools for database columns and data types
from sqlalchemy import (
    Column,
    BigInteger,
    String,
    DateTime,
    ForeignKey
)

# Import Base, the parent class for database models
from database.database import Base


# Represents the collar_devices table in PostgreSQL
class CollarDevice(Base):

    __tablename__ = "collar_devices"

    # Unique ID for each collar device
    device_id = Column(
        BigInteger,
        primary_key=True,
        index=True
    )

    # Connects this collar to a pet in the pets table
    pet_id = Column(
        BigInteger,
        ForeignKey("pets.pet_id"),
        nullable=False,
        unique=True
    )

    # Name of the collar device
    device_name = Column(String, nullable=False)

    # Unique serial number of the physical collar
    device_serial_number = Column(
        String,
        unique=True,
        nullable=False
    )

    # Software version installed on the collar
    firmware_version = Column(String)

    # Current status of the collar
    device_status = Column(String)

    # Date and time when the collar was assigned
    assigned_at = Column(DateTime(timezone=True))

    # Date and time when the record was created
    created_at = Column(DateTime(timezone=True))
