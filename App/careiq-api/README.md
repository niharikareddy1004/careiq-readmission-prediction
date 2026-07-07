# CareIQ API

Hospital Readmission Risk Scoring — FastAPI + Docker

## Project Structure

```
careiq-api/
  app/
    __init__.py
    main.py        ← FastAPI routes
    model.py       ← load model, encode features, predict
    schemas.py     ← input/output validation
  model/
    careiq_model.pkl   ← your saved XGBoost model (you provide this)
  requirements.txt
  Dockerfile
  .dockerignore
```

---

## STEP 1 — Save your model correctly (run in notebook)

Your notebook currently saves with `pickle`. That works, but you must
also re-save the model AFTER re-running the full notebook so the pkl
matches the exact feature order below.

Add this at the end of your notebook (replace the existing save cell):

```python
import pickle, json

# Save model
with open('C:/pgdata/careiq_model.pkl', 'wb') as f:
    pickle.dump(xgb_model, f)

# Save feature order for verification
feature_columns = list(X.columns)
with open('C:/pgdata/careiq_features.json', 'w') as f:
    json.dump(feature_columns, f)

print("Features saved in order:", feature_columns)
```

Then copy `careiq_model.pkl` into the `model/` folder of this project.

---

## IMPORTANT — Label Encoder Fix

Your notebook used a new `LabelEncoder()` in a loop but never saved
the fitted encoders. This means the API must replicate the same
alphabetical encoding sklearn would have applied.

The `model.py` file already handles this with hardcoded dictionaries
that match sklearn's alphabetical sort order exactly. No action needed
unless you add new category values to the dataset.

---

## STEP 2 — Verify feature order

After running the notebook, check that `careiq_features.json` contains
this exact order:

```
['season', 'gender', 'region', 'primary_diagnosis', 'treatment_type',
 'insurance_type', 'discharge_disposition', 'age_group', 'age',
 'comorbidities_count', 'length_of_stay', 'medications_count',
 'followup_visits_last_year', 'prev_readmissions', 'readmission_risk',
 'admission_month', 'admission_year']
```

If your order differs, update `FEATURE_ORDER` in `app/model.py`.

---

## STEP 3 — Build and run with Docker

```bash
# From inside careiq-api/ folder:

# Build
docker build -t careiq-api .

# Run
docker run -d -p 8000:8000 --name careiq careiq-api

# Test health
curl http://localhost:8000/health

# Interactive docs (open in browser)
http://localhost:8000/docs
```

---

## STEP 4 — Test a prediction

```bash
curl -X POST http://localhost:8000/predict \
  -H "Content-Type: application/json" \
  -d '{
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
  }'
```

Expected response:
```json
{
  "readmission_probability": 0.91,
  "risk_level": "HIGH",
  "risk_color": "red",
  "recommendation": "Enhanced discharge planning required. Schedule follow-up within 48 hours."
}
```

---

## Stopping the container

```bash
docker stop careiq
docker rm careiq
```

---

## Next steps (planned)
- [ ] Connect to Streamlit app via `requests.post()`
- [ ] Add SHAP explainability endpoint (`/explain`)
- [ ] Deploy to AWS ECR + Lambda or EC2
- [ ] Add LLM-based clinical summary layer
