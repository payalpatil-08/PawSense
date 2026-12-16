
# Import SQLAlchemy column types and ForeignKey
from sqlalchemy import (
    Column,
    BigInteger,
    String,
    Numeric,
    Integer,
    DateTime,
    ForeignKey
)

# Import Base, the parent class for all database models
from database.database import Base


# ActivityRecord represents the activity_records table
class ActivityRecord(Base):

    __tablename__ = "activity_records"

    # Unique ID for each activity record
    activity_id = Column(BigInteger, primary_key=True, index=True)

    # Collar device that recorded this activity
    # ForeignKey connects this column to the collar_devices table
    device_id = Column(
        BigInteger,
        ForeignKey("collar_devices.device_id"),
        nullable=False
    )

    # Type of activity: Walking, Running, Sleeping, Playing, etc.
    activity_type = Column(String(50))

    # Movement measurement recorded by the collar
    movement_value = Column(Numeric(10, 2))

    # Duration of the activity in seconds
    activity_duration_seconds = Column(Integer)

    # Date and time when the activity was recorded
    recorded_at = Column(DateTime(timezone=True))
