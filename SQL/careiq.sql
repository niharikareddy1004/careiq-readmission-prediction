-- Query 1: Total Patients
SELECT COUNT(*) AS total_patients 
FROM patients;

-- Query 2: Age Range
SELECT 
    MIN(age) AS youngest_patient,
    MAX(age) AS oldest_patient,
    ROUND(AVG(age), 1) AS average_age
FROM patients;

-- Query 3: Age Group Distribution
SELECT 
    COUNT(*) AS total_patients,
    SUM(CASE WHEN age BETWEEN 18 AND 30 THEN 1 ELSE 0 END) AS young_adult_count,
    ROUND(SUM(CASE WHEN age BETWEEN 18 AND 30 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS young_adult_pctg,
    SUM(CASE WHEN age BETWEEN 31 AND 45 THEN 1 ELSE 0 END) AS middle_aged_count,
    ROUND(SUM(CASE WHEN age BETWEEN 31 AND 45 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS middle_aged_pctg,
    SUM(CASE WHEN age BETWEEN 46 AND 60 THEN 1 ELSE 0 END) AS pre_senior_count,
    ROUND(SUM(CASE WHEN age BETWEEN 46 AND 60 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS pre_senior_pctg,
    SUM(CASE WHEN age BETWEEN 61 AND 75 THEN 1 ELSE 0 END) AS senior_count,
    ROUND(SUM(CASE WHEN age BETWEEN 61 AND 75 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS senior_pctg,
    SUM(CASE WHEN age > 75 THEN 1 ELSE 0 END) AS elderly_count,
    ROUND(SUM(CASE WHEN age > 75 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS elderly_pctg
FROM patients;

-- Query 4: Gender Distribution

SELECT count(*) AS total_patients,
    SUM(CASE WHEN gender = 'Male'   THEN 1 ELSE 0 END) AS Male_count,
	ROUND(SUM(CASE WHEN gender = 'Male' THEN 1 ELSE 0 END)*100.0 / COUNT(*),1) AS Male_pctg,
    SUM(CASE WHEN gender = 'Female' THEN 1 ELSE 0 END) AS Female_count,
	ROUND(SUM(CASE WHEN gender = 'Female' THEN 1 ELSE 0 END)*100.0 / COUNT(*),1) AS Female_pctg
FROM patients;

-- Query 5: region wise segregation
SELECT 
    region, 
    COUNT(*) AS total_patients,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM patients), 1) AS percentage
FROM patients
GROUP BY region
ORDER BY total_patients DESC;

-- Query 6: Readmission Analysis
SELECT region, COUNT(*) AS total_patients,
SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) AS readmitted,
SUM(CASE WHEN label = 0 THEN 1 ELSE 0 END ) AS not_readmitted,
ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) * 100.0 / COUNT(*),1) AS readmission_rate
FROM patients
GROUP BY region
ORDER BY readmission_rate DESC;

-- -- QUERY 6.A: Readmission by disease
SELECT primary_diagnosis, COUNT(*) AS total_patients,
SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) AS readmitted,
SUM(CASE WHEN label = 0 THEN 1 ELSE 0 END ) AS not_readmitted,
ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) * 100.0 / COUNT(*),1) AS readmission_rate
FROM patients
GROUP BY primary_diagnosis
ORDER BY readmission_rate DESC;

-- -- Query 6.B: Readmission by Age Group
SELECT 
    CASE
        WHEN age BETWEEN 18 AND 30 THEN 'Young Adult'
        WHEN age BETWEEN 31 AND 45 THEN 'Middle Aged'
        WHEN age BETWEEN 46 AND 60 THEN 'Pre-Senior'
        WHEN age BETWEEN 61 AND 75 THEN 'Senior'
        ELSE 'Elderly'
    END AS age_group,
    COUNT(*) AS total_patients,
    SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END) AS readmitted,
    SUM(CASE WHEN label = 0 THEN 1 ELSE 0 END) AS not_readmitted,
    ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS readmission_rate
FROM patients
GROUP BY age_group
ORDER BY readmission_rate DESC;

-- -- Query 6.C: Readmission by Insurance Type
SELECT insurance_type, COUNT(*) AS total_patients,
SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) AS readmitted,
SUM(CASE WHEN label = 0 THEN 1 ELSE 0 END ) AS not_readmitted,
ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) * 100.0 / COUNT(*),1) AS readmission_rate
FROM patients
GROUP BY insurance_type
ORDER BY readmission_rate DESC;

-- Query 7 : Overall data arthmetic  calculations
-- length of stay
SELECT MIN(length_of_stay) AS min_stay_days, MAX(length_of_stay) AS max_stay_days, ROUND(AVG(length_of_stay),1) AS avg_stay_days
FROM patients;
-- avg lenght of stay per diagnosis
SELECT primary_diagnosis, ROUND(AVG(length_of_stay),1) AS avg_stay_days
FROM patients
GROUP BY primary_diagnosis
ORDER BY avg_stay_days DESC;

--seasonal analysis
SELECT season, ROUND(AVG(length_of_stay),1) AS avg_stay_days
FROM patients
GROUP BY season
ORDER BY avg_stay_days DESC;

-- season wise readmission rate
SELECT season,COUNT(*) AS total_patients,
SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) AS readmitted,
SUM(CASE WHEN label = 0 THEN 1 ELSE 0 END ) AS not_readmitted,
ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) * 100.0 / COUNT(*),1) AS readmission_rate
FROM patients
GROUP BY season
ORDER BY readmission_rate DESC;
-- treatment type
SELECT treatment_type, COUNT(*) AS total_patients,
SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) AS readmitted,
SUM(CASE WHEN label = 0 THEN 1 ELSE 0 END ) AS not_readmitted,
ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) * 100.0 / COUNT(*),1) AS readmission_rate
FROM patients
GROUP BY treatment_type
ORDER BY readmission_rate DESC;

-- most medication and avg comorbidities
SELECT primary_diagnosis, COUNT(*) AS total_patients, ROUND(AVG(medications_count),1) AS avg_med_count, ROUND(AVG(comorbidities_count),1) AS avg_comorbidities_count,
SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) AS readmitted,
SUM(CASE WHEN label = 0 THEN 1 ELSE 0 END ) AS not_readmitted,
ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) * 100.0 / COUNT(*),1) AS readmission_rate
FROM patients
GROUP BY primary_diagnosis
ORDER BY readmission_rate DESC;

--categorizing readmission risk
SELECT primary_diagnosis, COUNT(*) AS total_patients,
SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) AS readmitted,
SUM(CASE WHEN label = 0 THEN 1 ELSE 0 END ) AS not_readmitted,
ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) * 100.0 / COUNT(*),1) AS readmission_rate,
CASE WHEN ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) between 80 and 100 THEN 'high_risk'
 WHEN ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) between 50 and 79 THEN 'medium_risk'
 WHEN ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) between 00 and 49 THEN 'low_risk'
END AS risk_category
FROM patients
GROUP BY primary_diagnosis
ORDER BY readmission_rate DESC;

--  Discharge Disposition Analysis

SELECT discharge_disposition, count(*) AS total_patients, ROUND(AVG(length_of_stay),1) AS avg_stay,
SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) AS readmitted,
SUM(CASE WHEN label = 0 THEN 1 ELSE 0 END ) AS not_readmitted,
ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) * 100.0 / COUNT(*),1) AS readmission_rate
FROM patients
GROUP BY discharge_disposition
ORDER BY readmission_rate DESC;

-- -- Previous Readmissions Impact

SELECT prev_readmissions, count(*) AS total_patients,
SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) AS readmitted,
SUM(CASE WHEN label = 0 THEN 1 ELSE 0 END ) AS not_readmitted,
ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) * 100.0 / COUNT(*),1) AS readmission_rate
FROM patients
GROUP BY prev_readmissions
ORDER BY readmission_rate DESC;

-- --Follow Up Visits Impact

SELECT followup_visits_last_year, count(*) AS total_patients,
SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) AS readmitted,
SUM(CASE WHEN label = 0 THEN 1 ELSE 0 END ) AS not_readmitted,
ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) * 100.0 / COUNT(*),1) AS readmission_rate
FROM patients
GROUP BY followup_visits_last_year
ORDER BY readmission_rate DESC;

-- --  Overall Hospital KPIs

SELECT count(*) AS total_patients, ROUND(AVG(length_of_stay),1) AS avg_stay_days, 
ROUND(AVG(medications_count),1) AS avg_med_count, ROUND(AVG(comorbidities_count),1) AS avg_comorbidities_count,
SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) AS readmitted,
SUM(CASE WHEN label = 0 THEN 1 ELSE 0 END ) AS not_readmitted,
ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) * 100.0 / COUNT(*),1) AS readmission_rate,
CASE WHEN ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) between 80 and 100 THEN 'high_risk'
 WHEN ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) between 50 and 79 THEN 'medium_risk'
 WHEN ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) between 00 and 49 THEN 'low_risk'
END AS risk_category
FROM patients;

-- --Readmission rate

SELECT EXTRACT(YEAR FROM admission_date) AS Year,EXTRACT(MONTH FROM admission_date) AS Month, count(*) AS total_patients,
ROUND(SUM(CASE WHEN label = 1 THEN 1 ELSE 0 END ) * 100.0 / COUNT(*),1) AS readmission_rate
FROM patients
GROUP BY Year,Month
ORDER BY Year, Month;



