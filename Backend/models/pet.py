
# Import SQLAlchemy tools for defining database columns
from sqlalchemy import (
    Column,
    BigInteger,
    String,
    Date,
    Numeric,
    DateTime,
    ForeignKey
)

# Import Base to connect this model to our database
from database.database import Base


# Define the Pet database model
class Pet(Base):

    # Connect this model to the existing PostgreSQL pets table
    __tablename__ = "pets"

    # Unique ID for every pet (Primary Key)
    pet_id = Column(BigInteger, primary_key=True, index=True)

    # Connect each pet to its owner in the users table
    owner_id = Column(
        BigInteger,
        ForeignKey("users.user_id"),
        nullable=False
    )

    # Pet's name
    name = Column(String, nullable=False)

    # Pet's species (Dog by default is handled by the API schema)
    species = Column(String, nullable=False)

    # Additional pet details
    breed = Column(String)
    sex = Column(String)
    date_of_birth = Column(Date)
    weight_kg = Column(Numeric(5, 2))

    # Date and time when the pet record was created
    created_at = Column(DateTime(timezone=True))
