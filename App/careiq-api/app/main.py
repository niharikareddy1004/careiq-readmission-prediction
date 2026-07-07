from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from app.schemas import PatientInput, PredictionOutput
from app.model import predict_readmission

app = FastAPI(
    title="CareIQ API",
    description="Hospital Readmission Risk Scoring — XGBoost model trained on 8K patient records",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/health")
def health_check():
    return {"status": "healthy", "model": "CareIQ XGBoost v1.0"}


@app.post("/predict", response_model=PredictionOutput)
def predict(patient: PatientInput):
    try:
        return predict_readmission(patient)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/")
def root():
    return {
        "message": "CareIQ API is running",
        "docs": "/docs",
        "health": "/health",
        "predict": "POST /predict"
    }
