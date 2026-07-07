from pydantic import BaseModel, Field
from typing import Literal

class PatientInput(BaseModel):
    # Numeric features
    age: int = Field(..., ge=18, le=100, description="Patient age")
    comorbidities_count: int = Field(..., ge=0, le=20)
    length_of_stay: int = Field(..., ge=1, le=60)
    medications_count: int = Field(..., ge=0, le=50)
    followup_visits_last_year: int = Field(..., ge=0, le=30)
    prev_readmissions: int = Field(..., ge=0, le=10)
    readmission_risk: float = Field(..., ge=0.0, le=1.0)
    admission_month: int = Field(..., ge=1, le=12)
    admission_year: int = Field(..., ge=2020, le=2030)

    # Categorical features — constrained to known values
    season: Literal["Winter", "Spring", "Summer", "Fall"]
    gender: Literal["Male", "Female"]
    region: Literal["North", "South", "East", "West", "Central"]
    primary_diagnosis: Literal[
        "Heart Failure", "COPD", "Pneumonia",
        "Sepsis", "Stroke", "Kidney Disease"
    ]
    treatment_type: Literal["Medical", "Surgical", "Observation"]
    insurance_type: Literal["Medicare", "Medicaid", "Private", "Uninsured"]
    discharge_disposition: Literal[
        "Home", "SNF", "Rehab", "AMA", "Expired"
    ]
    age_group: Literal[
        "Young Adult", "Middle Aged", "Pre-Senior", "Senior", "Elderly"
    ]

    class Config:
        json_schema_extra = {
            "example": {
                "age": 72,
                "comorbidities_count": 4,
                "length_of_stay": 9,
                "medications_count": 14,
                "followup_visits_last_year": 6,
                "prev_readmissions": 3,
                "readmission_risk": 0.85,
                "admission_month": 1,
                "admission_year": 2023,
                "season": "Winter",
                "gender": "Female",
                "region": "Central",
                "primary_diagnosis": "COPD",
                "treatment_type": "Medical",
                "insurance_type": "Medicare",
                "discharge_disposition": "SNF",
                "age_group": "Senior"
            }
        }


class PredictionOutput(BaseModel):
    readmission_probability: float
    risk_level: str          # HIGH / MEDIUM / LOW
    risk_color: str          # red / yellow / green
    recommendation: str
