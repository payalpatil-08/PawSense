from sqlalchemy import Column, BigInteger, String, Date, Text, DateTime
from database.database import Base


class Vaccination(Base):
    __tablename__ = "vaccinations"

    vaccination_id = Column(BigInteger, primary_key=True, index=True)
    pet_id = Column(BigInteger, nullable=False)
    vaccine_name = Column(String, nullable=False)
    administered_on = Column(Date, nullable=False)
    next_due_on = Column(Date)
    veterinarian = Column(String)
    notes = Column(Text)
    created_at = Column(DateTime(timezone=True))