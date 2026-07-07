import pickle
import numpy as np
from pathlib import Path
from app.schemas import PatientInput, PredictionOutput

# ── Label encoding maps ──────────────────────────────────────────────────────
# These replicate the exact alphabetical order sklearn LabelEncoder assigns
# when fit_transform is called. LabelEncoder sorts unique values alphabetically
# and assigns 0, 1, 2... in that order.
# Since the notebook used a fresh LabelEncoder per column (not saved),
# we reconstruct the same mapping here manually.

ENCODINGS = {
    "season": {"Fall": 0, "Spring": 1, "Summer": 2, "Winter": 3},
    "gender": {"Female": 0, "Male": 1},
    "region": {"Central": 0, "East": 1, "North": 2, "South": 3, "West": 4},
    "primary_diagnosis": {
        "COPD": 0, "Heart Failure": 1, "Kidney Disease": 2,
        "Pneumonia": 3, "Sepsis": 4, "Stroke": 5
    },
    "treatment_type": {"Medical": 0, "Observation": 1, "Surgical": 2},
    "insurance_type": {
        "Medicaid": 0, "Medicare": 1, "Private": 2, "Uninsured": 3
    },
    "discharge_disposition": {
        "AMA": 0, "Expired": 1, "Home": 2, "Rehab": 3, "SNF": 4
    },
    "age_group": {
        "Elderly": 0, "Middle Aged": 1, "Pre-Senior": 2,
        "Senior": 3, "Young Adult": 4
    },
}

# ── Feature order must match X.columns from notebook exactly ─────────────────
# From notebook: df_model.drop(['patient_id','admission_date'], axis=1)
# then label-encoded cats, then drop 'label'
# Resulting column order:
FEATURE_ORDER = [
    "season", "age", "gender", "region", "primary_diagnosis",
    "comorbidities_count", "length_of_stay", "treatment_type",
    "medications_count", "followup_visits_last_year", "prev_readmissions",
    "insurance_type", "discharge_disposition", "readmission_risk",
    "admission_month", "admission_year", "age_group",
]

# ── Load model once at startup ────────────────────────────────────────────────
MODEL_PATH = Path("model/careiq_model.pkl")

try:
    with open(MODEL_PATH, "rb") as f:
        model = pickle.load(f)
    print("✅ CareIQ model loaded successfully")
except FileNotFoundError:
    raise RuntimeError(
        f"Model file not found at {MODEL_PATH}. "
        "Run your notebook and save the model first."
    )


def _encode(patient: PatientInput) -> np.ndarray:
    """Convert PatientInput to the numeric feature vector the model expects."""
    raw = {
        "season":                  ENCODINGS["season"][patient.season],
        "gender":                  ENCODINGS["gender"][patient.gender],
        "region":                  ENCODINGS["region"][patient.region],
        "primary_diagnosis":       ENCODINGS["primary_diagnosis"][patient.primary_diagnosis],
        "treatment_type":          ENCODINGS["treatment_type"][patient.treatment_type],
        "insurance_type":          ENCODINGS["insurance_type"][patient.insurance_type],
        "discharge_disposition":   ENCODINGS["discharge_disposition"][patient.discharge_disposition],
        "age_group":               ENCODINGS["age_group"][patient.age_group],
        "age":                     patient.age,
        "comorbidities_count":     patient.comorbidities_count,
        "length_of_stay":          patient.length_of_stay,
        "medications_count":       patient.medications_count,
        "followup_visits_last_year": patient.followup_visits_last_year,
        "prev_readmissions":       patient.prev_readmissions,
        "readmission_risk":        patient.readmission_risk,
        "admission_month":         patient.admission_month,
        "admission_year":          patient.admission_year,
    }
    return np.array([[raw[f] for f in FEATURE_ORDER]])


def predict_readmission(patient: PatientInput) -> PredictionOutput:
    features = _encode(patient)
    prob = float(model.predict_proba(features)[0][1])

    if prob >= 0.75:
        risk_level = "HIGH"
        risk_color = "red"
        recommendation = "Enhanced discharge planning required. Schedule follow-up within 48 hours."
    elif prob >= 0.50:
        risk_level = "MEDIUM"
        risk_color = "yellow"
        recommendation = "Moderate risk. Schedule follow-up visit within 7 days."
    else:
        risk_level = "LOW"
        risk_color = "green"
        recommendation = "Standard discharge protocol. Routine follow-up as needed."

    return PredictionOutput(
        readmission_probability=round(prob, 3),
        risk_level=risk_level,
        risk_color=risk_color,
        recommendation=recommendation,
    )
