---------------------1. Disease prevalence by race
SELECT
    dr.race_description,
    dd.disease_name,
    COUNT(DISTINCT fde.patient_key) AS patient_count
FROM fact_disease_episode fde
JOIN dim_race dr
  ON dr.race_key = fde.race_key
JOIN dim_disease dd
  ON dd.disease_key = fde.disease_key
GROUP BY
    dr.race_description,
    dd.disease_name
ORDER BY
    dr.race_description,
    dd.disease_name;

------------------2. Disease prevalence by country and year
SELECT
    dl.country_name,
    ddt.year,
    dd.disease_name,
    COUNT(DISTINCT fde.patient_key) AS patient_count
FROM fact_disease_episode fde
JOIN dim_location dl
  ON dl.location_key = fde.location_key
JOIN dim_date ddt
  ON ddt.date_key = fde.diagnosis_date_key
JOIN dim_disease dd
  ON dd.disease_key = fde.disease_key
GROUP BY
    dl.country_name,
    ddt.year,
    dd.disease_name
ORDER BY
    dl.country_name,
    ddt.year,
    dd.disease_name;

--------------3. Average treatment effectiveness by disease × medicine
SELECT
    dd.disease_name,
    dm.name AS medicine_name,
    ROUND(AVG(fte.effectiveness_percent), 2) AS avg_effectiveness
FROM fact_treatment_effectiveness fte
JOIN dim_disease dd
  ON dd.disease_key = fte.disease_key
JOIN dim_medicine dm
  ON dm.medicine_key = fte.medicine_key
GROUP BY
    dd.disease_name,
    dm.name
ORDER BY
    avg_effectiveness DESC;


-------------4.Race disease propensity vs observed prevalence
WITH observed AS (
    SELECT
        fde.race_key,
        fde.disease_key,
        COUNT(DISTINCT fde.patient_key) AS patient_count
    FROM fact_disease_episode fde
    GROUP BY fde.race_key, fde.disease_key
),
max_obs AS (
    SELECT
        disease_key,
        MAX(patient_count) AS max_patient_count
    FROM observed
    GROUP BY disease_key
)
SELECT
    dr.race_description,
    dd.disease_name,
    frdp.propensity_value,
    o.patient_count,
    CASE
        WHEN m.max_patient_count > 0 THEN ROUND(o.patient_count::NUMERIC / m.max_patient_count, 2)
        ELSE NULL
    END AS observed_index
FROM observed o
JOIN max_obs m
  ON m.disease_key = o.disease_key
JOIN dim_race dr
  ON dr.race_key = o.race_key
JOIN dim_disease dd
  ON dd.disease_key = o.disease_key
JOIN fact_race_disease_propensity frdp
  ON frdp.race_key = o.race_key
 AND frdp.disease_key = o.disease_key
ORDER BY
    dd.disease_name,
    dr.race_description;

--------5. TB case trends by country and year
SELECT
    country,
    year,
    SUM(child_cases)   AS total_child_cases,
    SUM(adult_cases)   AS total_adult_cases,
    SUM(elderly_cases) AS total_elderly_cases
FROM fact_tb_cases
GROUP BY country, year
ORDER BY country, year;

---------6. Median disease severity by disease
SELECT
    dd.disease_name,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY fde.severity_value) AS median_severity
FROM fact_disease_episode fde
JOIN dim_disease dd
  ON dd.disease_key = fde.disease_key
GROUP BY dd.disease_name
ORDER BY median_severity DESC;

------------7. Disease recurrence rate (patients infected multiple times)
SELECT
    dd.disease_name,
    COUNT(*) FILTER (WHERE episode_count > 1) AS recurring_patients,
    COUNT(*) AS total_patients,
    ROUND(
        (COUNT(*) FILTER (WHERE episode_count > 1)::NUMERIC / COUNT(*)) * 100,
        2
    ) AS recurrence_percent
FROM (
    SELECT
        patient_key,
        disease_key,
        COUNT(*) AS episode_count
    FROM fact_disease_episode
    GROUP BY patient_key, disease_key
) ep
JOIN dim_disease dd
  ON dd.disease_key = ep.disease_key
GROUP BY dd.disease_name
ORDER BY recurrence_percent DESC;


------------8. Fastest recovering diseases (average recovery duration)

SELECT
    dd.disease_name,
    ROUND(AVG(rdx.full_date - ddx.full_date), 1) AS avg_recovery_days
FROM fact_disease_episode fde
JOIN dim_date ddx ON ddx.date_key = fde.diagnosis_date_key
JOIN dim_date rdx ON rdx.date_key = fde.recovery_date_key
JOIN dim_disease dd ON dd.disease_key = fde.disease_key
WHERE fde.recovery_date_key IS NOT NULL
GROUP BY dd.disease_name
ORDER BY avg_recovery_days;

--------9. Top 10 cities by disease burden
SELECT
    dl.city_name,
    dl.country_name,
    COUNT(*) AS total_cases
FROM fact_disease_episode fde
JOIN dim_location dl
  ON dl.location_key = fde.location_key
GROUP BY dl.city_name, dl.country_name
ORDER BY total_cases DESC
LIMIT 10;



