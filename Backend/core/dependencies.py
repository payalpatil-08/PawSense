
# PyJWT library is used to handle and validate JWT authentication tokens
import jwt

# Depends: Connects dependencies to FastAPI endpoints
# HTTPException: Sends HTTP errors when something goes wrong
# status: Provides standard HTTP status codes
from fastapi import Depends, HTTPException, status

# HTTPBearer: Tells FastAPI to expect a Bearer token in the request
# HTTPAuthorizationCredentials: Stores the token received from the request
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials

# Session: Represents a connection/session with the PostgreSQL database
from sqlalchemy.orm import Session

# Import the database session function
from database.database import get_db

# Import the User database model
from models.user import User

# Import the function that decodes and verifies JWT tokens
from core.security import decode_access_token


# Create an HTTP Bearer authentication scheme.
# FastAPI will use this to receive the access token from API requests.
security = HTTPBearer()


# This function identifies the currently logged-in user.
# It will be used by protected API endpoints.
def get_current_user(

    # Receive the Bearer token from the request header
    credentials: HTTPAuthorizationCredentials = Depends(security),

    # Get a database session to search for the user
    db: Session = Depends(get_db)

):

    # Extract the actual JWT token from the Authorization header
    token = credentials.credentials

    try:
        # Decode the token and verify its signature and expiry
        payload = decode_access_token(token)

        # Extract the user ID stored in the token.
        # The ID is converted into an integer for database searching.
        user_id = int(payload.get("sub"))

        # Make sure the user ID is a positive number
        if user_id <= 0:
            raise ValueError("Invalid user ID")

    # Handle invalid, expired or incorrectly formatted tokens
    except (jwt.InvalidTokenError, ValueError, TypeError):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired access token",
            headers={"WWW-Authenticate": "Bearer"}
        )

    # Search for the user in PostgreSQL using the extracted user ID
    current_user = (
        db.query(User)
        .filter(User.user_id == user_id)
        .first()
    )

    # If the user ID does not exist in the database, reject the request
    if current_user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="User not found"
        )

    # Return the user object.
    # Protected endpoints can now access this user's information.
    return current_user
