import uuid
from datetime import datetime

from pydantic import BaseModel


class UserBase(BaseModel):
    email: str
    full_name: str | None = None
    role: str = "viewer"
    position: str | None = None
    department: str | None = None


class UserResponse(UserBase):
    id: uuid.UUID
    tenant_id: uuid.UUID
    avatar_url: str | None = None
    is_active: bool
    created_at: datetime
    updated_at: datetime

    model_config = {"from_attributes": True}
