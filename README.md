# 🏥 CareIQ — Hospital Readmission Prediction System

End-to-end healthcare analytics pipeline that predicts 30-day patient readmission risk, built across **PostgreSQL → Python/XGBoost → Power BI → Streamlit**.

![Python](https://img.shields.io/badge/Python-3.10-blue)
![XGBoost](https://img.shields.io/badge/XGBoost-ML-orange)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Database-blue)
![Streamlit](https://img.shields.io/badge/Streamlit-App-red)

## 🎯 Overview

Hospital readmissions within 30 days are a major driver of avoidable healthcare cost. CareIQ ingests patient admission records, analyzes readmission drivers with SQL, trains an XGBoost classifier to flag high-risk patients at discharge, and surfaces the results through both a Power BI dashboard (for care management teams) and a live Streamlit risk-scoring tool (for individual patient assessment).

**Key result: 92% recall on high-risk (readmitted) patients** — prioritizing catching at-risk patients over overall accuracy, since a missed high-risk patient is far costlier than a false alarm in a clinical setting.

## 📊 Dataset

- **Source:** Kaggle — Hospital Patient Readmission Dataset
- **Records:** 8,000 patients, 17 features (age, diagnosis, comorbidities, length of stay, insurance type, prior readmissions, etc.)
- **Target:** Binary label — readmitted within 30 days (1) vs. not (0)

## 🔍 Key Findings (SQL Analysis)

| Finding | Value |
|---|---|
| Overall readmission rate | 77.3% |
| Highest-risk age group | Elderly (75+) — 96.5% |
| Highest-risk diagnosis | COPD / Sepsis — 86.9% |
| Highest-risk insurance type | Medicare — 95.4% |
| Patients with 5 prior readmissions | 100% readmission rate |
| Seasonal peak | Winter — 80.7% |

17 SQL queries covering demographic breakdowns, regional analysis, diagnosis-level risk, and time-based trends are in [`SQL/careiq.sql`](SQL/careiq.sql).

## 🤖 Machine Learning

- **Models compared:** Random Forest vs. XGBoost
- **Train/test split:** 70/30 (5,600 / 2,400 patients)
- **Final model:** XGBoost — 80% accuracy, **92% recall on readmitted patients**
- **Top predictive features:** prior readmission risk score, age, admission month

Full EDA and model training in [`Notebooks/healthcarepython.ipynb`](Notebooks/healthcarepython.ipynb).

## 📈 Power BI Dashboard

2-page interactive dashboard (10 visuals) with cross-filtering across region, diagnosis, age group, and seasonal trends.
📁 [`Dashboards/Healthcare_Dashboard.pbix`](Dashboards/Healthcare_Dashboard.pbix)

## 🖥️ Live Risk Scorer (Streamlit)

A clinician-facing tool that takes patient details at discharge and returns a real-time readmission risk score (Low / Medium / High) with recommended next steps.

```bash
streamlit run App/careiq_app.py
```

**Example outputs:**
- 75-year-old, COPD, 4 prior readmissions → **91% HIGH RISK**
- 25-year-old, fracture, no prior readmissions → **61% MEDIUM RISK**

## 🚀 API Deployment (FastAPI + Docker)

The model is also served as a containerized REST API for production-style deployment, located in [`App/careiq-api/`](App/careiq-api/).

## 🛠️ Tech Stack

`PostgreSQL` · `Python` (pandas, scikit-learn, XGBoost) · `Jupyter` · `Power BI` · `Streamlit` · `FastAPI` · `Docker`

## 📁 Project Structure

careiq-readmission-prediction/
├── Data/         # Dataset
├── Notebooks/    # EDA + model training
├── SQL/          # All 17 SQL analysis queries
├── App/          # Streamlit risk-scoring app + FastAPI deployment
├── Models/       # Trained model + feature list
└── Dashboards/   # Power BI dashboard

## 🚀 Running the Full Project

1. **Database:** Load `Data/hospital_readmission_dataset.csv` into PostgreSQL using the schema in `SQL/careiq.sql`
2. **Notebook:** `jupyter notebook Notebooks/healthcarepython.ipynb` → Kernel → Restart & Run All
3. **App:** `streamlit run App/careiq_app.py` → opens at `localhost:8501`
4. **Dashboard:** Open `Dashboards/Healthcare_Dashboard.pbix` in Power BI Desktop

---
*Built by Niharika Patlolla*


