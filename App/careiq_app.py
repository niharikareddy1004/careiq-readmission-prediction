import streamlit as st
import pickle
import json
import numpy as np

# Load model
with open('C:/pgdata/careiq_model.pkl', 'rb') as f:
    model = pickle.load(f)

# App title
st.set_page_config(page_title="CareIQ", page_icon="🏥")
st.title("🏥 CareIQ — Hospital Readmission Risk Scorer")
st.markdown("Predict 30-day readmission risk for hospital patients")
st.divider()

# Input fields
col1, col2 = st.columns(2)

with col1:
    age = st.number_input("Patient Age", min_value=18, max_value=95, value=57)
    gender = st.selectbox("Gender", ["Male", "Female"])
    region = st.selectbox("Region", ["North", "South", "East", "West", "Central"])
    primary_diagnosis = st.selectbox("Primary Diagnosis", [
        "Diabetes", "Hypertension", "Heart Failure", "COPD", 
        "Stroke", "Pneumonia", "Sepsis", "Kidney Disease",
        "Appendicitis", "Fracture", "Influenza"
    ])
    season = st.selectbox("Admission Season", ["Spring", "Summer", "Fall", "Winter"])
    insurance_type = st.selectbox("Insurance Type", [
        "Medicare", "Medicaid", "Private", "Uninsured"
    ])

with col2:
    length_of_stay = st.number_input("Length of Stay (days)", min_value=1, max_value=30, value=7)
    medications_count = st.number_input("Number of Medications", min_value=1, max_value=20, value=7)
    comorbidities_count = st.number_input("Comorbidities Count", min_value=0, max_value=10, value=4)
    prev_readmissions = st.number_input("Previous Readmissions", min_value=0, max_value=5, value=1)
    followup_visits = st.number_input("Follow-up Visits Last Year", min_value=0, max_value=10, value=3)
    treatment_type = st.selectbox("Treatment Type", [
        "Medical", "Surgical", "Interventional", "Conservative"
    ])
    discharge_disposition = st.selectbox("Discharge Disposition", [
        "Home", "Home Health", "Skilled Nursing", "Rehab"
    ])

st.divider()

# Encode inputs
def encode_input():
    gender_enc = 1 if gender == "Male" else 0
    season_enc = {"Spring": 1, "Summer": 2, "Fall": 0, "Winter": 3}[season]
    region_enc = {"Central": 0, "East": 1, "North": 2, "South": 3, "West": 4}[region]
    diagnosis_enc = {"Appendicitis": 0, "COPD": 1, "Diabetes": 2, "Fracture": 3,
                     "Heart Failure": 4, "Hypertension": 5, "Influenza": 6,
                     "Kidney Disease": 7, "Pneumonia": 8, "Sepsis": 9, "Stroke": 10}[primary_diagnosis]
    treatment_enc = {"Conservative": 0, "Interventional": 1, "Medical": 2, "Surgical": 3}[treatment_type]
    insurance_enc = {"Medicaid": 0, "Medicare": 1, "Private": 2, "Uninsured": 3}[insurance_type]
    discharge_enc = {"Home": 0, "Home Health": 1, "Rehab": 2, "Skilled Nursing": 3}[discharge_disposition]
    age_group_enc = 0 if age <= 30 else 1 if age <= 45 else 2 if age <= 60 else 3 if age <= 75 else 4
    admission_month = 6
    admission_year = 2024
    readmission_risk = 0.78

    return np.array([[season_enc, age, gender_enc, region_enc, diagnosis_enc,
                      comorbidities_count, length_of_stay, treatment_enc,
                      medications_count, followup_visits, prev_readmissions,
                      insurance_enc, discharge_enc, readmission_risk,
                      admission_month, admission_year, age_group_enc]])

# Predict button
if st.button("🔍 Calculate Readmission Risk", use_container_width=True):
    input_data = encode_input()
    risk_prob = model.predict_proba(input_data)[0][1]
    
    st.divider()
    st.subheader("Risk Assessment Result")
    
    if risk_prob >= 0.75:
        st.error(f"⚠️ HIGH RISK — {risk_prob:.0%} probability of readmission")
        st.error("Recommendation: Enhanced discharge planning and immediate follow-up care required")
    elif risk_prob >= 0.50:
        st.warning(f"⚡ MEDIUM RISK — {risk_prob:.0%} probability of readmission")
        st.warning("Recommendation: Schedule follow-up appointment within 7 days")
    else:
        st.success(f"✅ LOW RISK — {risk_prob:.0%} probability of readmission")
        st.success("Recommendation: Standard discharge protocol")
    
    # Show risk bar
    st.progress(float(risk_prob))
    st.caption(f"Risk Score: {risk_prob:.3f}")

st.divider()
st.caption("CareIQ — Hospital Readmission Prediction System | Built with XGBoost + Streamlit")