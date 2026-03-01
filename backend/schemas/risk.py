import uuid
from datetime import date, datetime

from pydantic import BaseModel, Field


class RiskBase(BaseModel):
    name: str = Field(..., max_length=500)
    description: str | None = None
    category_id: uuid.UUID | None = None
    owner_id: uuid.UUID | None = None
    status: str = "identified"
    inherent_likelihood: int | None = Field(None, ge=1, le=5)
    inherent_impact: int | None = Field(None, ge=1, le=5)
    residual_likelihood: int | None = Field(None, ge=1, le=5)
    residual_impact: int | None = Field(None, ge=1, le=5)
    risk_appetite: str | None = None
    response_strategy: str | None = None
    review_date: date | None = None
    tags: list[str] | None = None


class RiskCreate(RiskBase):
    pass


class RiskUpdate(BaseModel):
    name: str | None = Field(None, max_length=500)
    description: str | None = None
    category_id: uuid.UUID | None = None
    owner_id: uuid.UUID | None = None
    status: str | None = None
    inherent_likelihood: int | None = Field(None, ge=1, le=5)
    inherent_impact: int | None = Field(None, ge=1, le=5)
    residual_likelihood: int | None = Field(None, ge=1, le=5)
    residual_impact: int | None = Field(None, ge=1, le=5)
    risk_appetite: str | None = None
    response_strategy: str | None = None
    review_date: date | None = None
    tags: list[str] | None = None


class RiskResponse(RiskBase):
    id: uuid.UUID
    tenant_id: uuid.UUID
    code: str | None = None
    inherent_score: int | None = None
    residual_score: int | None = None
    identified_date: date | None = None
    created_at: datetime
    updated_at: datetime

    model_config = {"from_attributes": True}
