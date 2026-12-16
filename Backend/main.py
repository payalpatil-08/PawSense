
# Import FastAPI tools
from fastapi import FastAPI, Depends, HTTPException, status

# Import SQLAlchemy database session tools
from sqlalchemy.orm import Session
from sqlalchemy import text

# Import authentication dependency
from core.dependencies import get_current_user

# Import database connection function
from database.database import get_db

# Import User database model
from models.user import User

# Import Pydantic schemas for user registration and login
from schemas.user import UserCreate, UserResponse, UserLogin

# Import password security and JWT token functions
from core.security import (
    hash_password,
    verify_password,
    create_access_token
)

# Import Pet Management API router
from routers.pet import router as pet_router

# Import Vaccination Management API router
from routers.vaccination import router as vaccination_router

# Import Collar Device Management API router
from routers.collar_devices import router as collar_device_router

# Import Health Records API router
from routers.health_record import router as health_record_router

# Import Activity Records API router
from routers.activity_record import router as activity_record_router

# Import Dashboard API router
from routers.dashboard import router as dashboard_router


# --------------------------------------------------
# CREATE FASTAPI APPLICATION
# --------------------------------------------------

# Create the main FastAPI application
app = FastAPI(
    title="PawSense API",
    description="Backend API for the PawSense Smart Dog Collar",
    version="1.0.0"
)


# --------------------------------------------------
# REGISTER API ROUTERS
# --------------------------------------------------

# Register Pet Management API routes
app.include_router(pet_router)

# Register Vaccination Management API routes
app.include_router(vaccination_router)

# Register Collar Device Management API routes
app.include_router(collar_device_router)

# Register Health Records API routes
app.include_router(health_record_router)

# Register Activity Records API routes
app.include_router(activity_record_router)

# Register Dashboard API routes
app.include_router(dashboard_router)


# --------------------------------------------------
# 1. HOME ENDPOINT
# --------------------------------------------------

# Displays a welcome message when the API is opened
@app.get("/")
def home():
    return {
        "message": "Welcome to PawSense Backend!",
        "status": "Running"
    }


# --------------------------------------------------
# 2. HEALTH CHECK ENDPOINT
# --------------------------------------------------

# Checks whether the FastAPI application is running
@app.get("/health")
def health_check():
    return {
        "status": "Healthy",
        "project": "PawSense"
    }


# --------------------------------------------------
# 3. DATABASE CHECK ENDPOINT
# --------------------------------------------------

# Checks whether FastAPI can communicate with PostgreSQL
@app.get("/db-check")
def database_check(db: Session = Depends(get_db)):

    # Execute an SQL query to get the current database name
    database_name = db.execute(
        text("SELECT current_database()")
    ).scalar_one()

    return {
        "status": "Connected",
        "database": database_name
    }


# --------------------------------------------------
# 4. USER REGISTRATION ENDPOINT
# --------------------------------------------------

# Creates a new user account
@app.post(
    "/register",
    response_model=UserResponse,
    status_code=status.HTTP_201_CREATED
)
def register_user(user: UserCreate, db: Session = Depends(get_db)):

    # Check whether the email is already registered
    existing_user = db.query(User).filter(
        User.email == user.email
    ).first()

    # If the email already exists, return HTTP 409 Conflict
    if existing_user:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Email is already registered"
        )

    # Hash the password before storing it in the database
    hashed_password = hash_password(user.password)

    # Create a new User object with the submitted information
    new_user = User(
        full_name=user.full_name,
        email=user.email,
        password_hash=hashed_password
    )

    # Add the new user to the database session
    db.add(new_user)

    # Save the new user permanently in PostgreSQL
    db.commit()

    # Refresh the object to retrieve database-generated values
    db.refresh(new_user)

    # Return the registered user's information
    return new_user


# --------------------------------------------------
# 5. USER LOGIN ENDPOINT
# --------------------------------------------------

# Authenticates an existing user and generates a JWT token
@app.post("/login")
def login_user(user: UserLogin, db: Session = Depends(get_db)):

    # Find the user in PostgreSQL using their email
    existing_user = db.query(User).filter(
        User.email == user.email
    ).first()

    # Reject the login if the email does not exist
    if not existing_user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password"
        )

    # Compare the entered password with the stored password hash
    if not verify_password(
        user.password,
        existing_user.password_hash
    ):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password"
        )

    # Generate a JWT access token for the logged-in user
    access_token = create_access_token(
        data={"sub": str(existing_user.user_id)}
    )

    # Return the access token and basic user information
    return {
        "message": "Login successful",
        "access_token": access_token,
        "token_type": "bearer",
        "user_id": existing_user.user_id,
        "full_name": existing_user.full_name,
        "email": existing_user.email
    }


# --------------------------------------------------
# 6. PROTECTED ENDPOINT
# --------------------------------------------------

# Only users with a valid JWT access token can access this endpoint
@app.get("/protected")
def protected_route(
    current_user: User = Depends(get_current_user)
):

    # Return information about the authenticated user
    return {
        "message": "Authentication successful!",
        "user_id": current_user.user_id,
        "full_name": current_user.full_name,
        "email": current_user.email
    }
