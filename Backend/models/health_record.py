
# Import SQLAlchemy tools to define database table columns and data types
from sqlalchemy import (
    Column,
    BigInteger,
    Integer,
    Numeric,
    DateTime,
    ForeignKey
)

# Import Base, the parent class for all our database models
from database.database import Base


# HealthRecord represents the health_records table in PostgreSQL
class HealthRecord(Base):

    # Specify the name of the PostgreSQL table
    __tablename__ = "health_records"

    # Unique ID for every health record
    record_id = Column(BigInteger, primary_key=True, index=True)

    # ID of the collar device that collected these readings
    # ForeignKey connects this field to the collar_devices table
    device_id = Column(
        BigInteger,
        ForeignKey("collar_devices.device_id"),
        nullable=False
    )

    # Estimated heart rate in beats per minute (BPM)
    heart_rate = Column(Integer)

    # Estimated blood oxygen saturation percentage
    spo2 = Column(Numeric(5, 2))

    # Air-quality-related sensor reading from the MQ-135
    air_quality_value = Column(Numeric(10, 2))

    # Date and time when readings were collected
    recorded_at = Column(DateTime(timezone=True))
