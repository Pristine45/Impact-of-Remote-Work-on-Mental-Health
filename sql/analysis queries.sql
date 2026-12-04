CREATE SCHEMA remote_work_db;

SELECT * FROM remote_work;

ALTER TABLE remote_work
RENAME COLUMN ï»¿employee_id TO employee_id;

UPDATE remote_work
SET isolation_level = 'Moderate'
WHERE employee_id = 'EMP0002';

SET SQL_SAFE_UPDATES = 0;
SET SQL_SAFE_UPDATES = 1;

CREATE OR REPLACE VIEW v_analysis AS
SELECT employee_id, gender, job_role, industry, work_location,
  hours_worked_per_week, number_of_virtual_meetings, work_life_balance_rating,
  stress_level, mental_health_condition, has_condition,
  access_to_mental_health_resources, productivity_change,
  social_isolation_rating, isolation_level, satisfaction_with_remote_work,
  satisfaction_score, company_support_for_remote_work,
  physical_activity, sleep_quality, work_load_band
FROM remote_work;
SELECT COUNT(*) FROM v_analysis;

-- Problem Statement: the baseline
-- Question: what does the workforce look like overall
SELECT work_location, COUNT(*) n,
  ROUND(100*COUNT(*)/SUM(COUNT(*)) OVER(),1) pct
FROM v_analysis GROUP BY work_location;

SELECT productivity_change, COUNT(*) n,
  ROUND(100*COUNT(*)/SUM(COUNT(*)) OVER(),1) pct
FROM v_analysis GROUP BY productivity_change;

-- Objective 1: work location vs mental health condition
-- 1A: rates by setup
SELECT work_location, COUNT(*) n,
  ROUND(100*AVG(has_condition='Yes'),1) condition_pct,
  ROUND(100*AVG(mental_health_condition='Burnout'),1) burnout_pct,
  ROUND(100*AVG(mental_health_condition='Anxiety'),1) anxiety_pct,
  ROUND(100*AVG(mental_health_condition='Depression'),1) depression_pct
FROM v_analysis GROUP BY work_location;

-- 1B: counts for the chi-square test (copy into Excel)
SELECT work_location, mental_health_condition, COUNT(*) n
FROM v_analysis GROUP BY work_location, mental_health_condition
ORDER BY work_location, mental_health_condition;

-- 1C: does the pattern hold inside each industry?
SELECT 
    industry,
    work_location,
    COUNT(*) n,
    ROUND(100 * AVG(has_condition = 'Yes'), 1) condition_pct
FROM
    v_analysis
GROUP BY industry , work_location
HAVING COUNT(*) >= 30
ORDER BY industry , work_location;

-- Objective 2: stress, isolation and work-life balance setup
-- 2A: comparison table
SELECT work_location,
  ROUND(100*AVG(stress_level='High'),1) high_stress_pct,
  ROUND(100*AVG(isolation_level='High'),1) high_isolation_pct,
  ROUND(AVG(social_isolation_rating),2) avg_connection,
  ROUND(AVG(work_life_balance_rating),2) avg_wlb,
  ROUND(AVG(hours_worked_per_week),1) avg_hours,
  ROUND(AVG(number_of_virtual_meetings),1) avg_meetings
FROM v_analysis GROUP BY work_location;

-- 2B: stress counts for chi-square
SELECT work_location, stress_level, COUNT(*) n
FROM v_analysis GROUP BY work_location, stress_level;

-- 2C: rating distributions (full spread, not just averages)
SELECT work_location, social_isolation_rating, COUNT(*) n
FROM v_analysis GROUP BY work_location, social_isolation_rating
ORDER BY work_location, social_isolation_rating;

-- 2D: rating distributions (full spread, not just averages)
SELECT work_location, work_life_balance_rating, COUNT(*) n
FROM v_analysis GROUP BY work_location, work_life_balance_rating
ORDER BY work_location, work_life_balance_rating;

-- Ojective 3: Productivity change vs well-being support
-- 3A: productivity by setup
SELECT work_location, productivity_change, COUNT(*) n,
  ROUND(100*COUNT(*)/SUM(COUNT(*)) OVER(PARTITION BY work_location),1) pct_within_setup
FROM v_analysis GROUP BY work_location, productivity_change;

-- 3B: productivity vs well-being and support
SELECT productivity_change, COUNT(*) n,
  ROUND(100*AVG(has_condition='Yes'),1) condition_pct,
  ROUND(100*AVG(stress_level='High'),1) high_stress_pct,
  ROUND(AVG(work_life_balance_rating),2) avg_wlb,
  ROUND(AVG(company_support_for_remote_work),2) avg_support,
  ROUND(100*AVG(access_to_mental_health_resources='Yes'),1) resources_pct,
  ROUND(AVG(satisfaction_score),2) avg_satisfaction
FROM v_analysis GROUP BY productivity_change;

-- Objective 4: Interventions, with numbers
SELECT work_location, access_to_mental_health_resources res, COUNT(*) n,
  ROUND(100*AVG(has_condition='Yes'),1) condition_pct,
  ROUND(100*AVG(stress_level='High'),1) high_stress_pct
FROM v_analysis GROUP BY work_location, res ORDER BY work_location, res;

SELECT 'sleep_quality' AS factor, sleep_quality AS level, COUNT(*) n,
  ROUND(100*AVG(stress_level='High'),1) high_stress_pct,
  ROUND(100*AVG(has_condition='Yes'),1) condition_pct,
  ROUND(100*AVG(mental_health_condition='Burnout'),1) burnout_pct
FROM remote_work GROUP BY sleep_quality
UNION ALL
SELECT 'physical_activity', physical_activity, COUNT(*),
  ROUND(100*AVG(stress_level='High'),1), ROUND(100*AVG(has_condition='Yes'),1),
  ROUND(100*AVG(mental_health_condition='Burnout'),1)
FROM remote_work GROUP BY physical_activity
UNION ALL
SELECT 'access_to_resources', access_to_mental_health_resources, COUNT(*),
  ROUND(100*AVG(stress_level='High'),1), ROUND(100*AVG(has_condition='Yes'),1),
  ROUND(100*AVG(mental_health_condition='Burnout'),1)
FROM remote_work GROUP BY access_to_mental_health_resources
UNION ALL
SELECT 'company_support', CAST(company_support_for_remote_work AS CHAR), COUNT(*),
  ROUND(100*AVG(stress_level='High'),1), ROUND(100*AVG(has_condition='Yes'),1),
  ROUND(100*AVG(mental_health_condition='Burnout'),1)
FROM remote_work GROUP BY company_support_for_remote_work
UNION ALL
SELECT 'work_load_band', work_load_band, COUNT(*),
  ROUND(100*AVG(stress_level='High'),1), ROUND(100*AVG(has_condition='Yes'),1),
  ROUND(100*AVG(mental_health_condition='Burnout'),1)
FROM remote_work GROUP BY work_load_band
UNION ALL
SELECT 'isolation_level', isolation_level, COUNT(*),
  ROUND(100*AVG(stress_level='High'),1), ROUND(100*AVG(has_condition='Yes'),1),
  ROUND(100*AVG(mental_health_condition='Burnout'),1)
FROM remote_work GROUP BY isolation_level;

WITH scored AS (
  SELECT *,
    (sleep_quality='Poor') + (physical_activity='None')
    + (access_to_mental_health_resources='No') + (isolation_level='High')
    + (work_load_band='Over 50') + (company_support_for_remote_work<=2) AS risk_points
  FROM remote_work)
SELECT risk_points, COUNT(*) AS n,
  ROUND(100*AVG(stress_level='High'),1) AS high_stress_pct,
  ROUND(100*AVG(has_condition='Yes'),1) AS condition_pct,
  ROUND(100*AVG(mental_health_condition='Burnout'),1) AS burnout_pct
FROM scored GROUP BY risk_points ORDER BY risk_points; 

CREATE OR REPLACE VIEW v_factors AS
SELECT 'Sleep quality' AS factor, CAST(sleep_quality AS CHAR) AS level_name,
  CASE sleep_quality WHEN 'Poor' THEN 1 WHEN 'Average' THEN 2 ELSE 3 END AS ord,
  COUNT(*) AS employees, ROUND(AVG(stress_level='High'),3) AS high_stress,
  ROUND(AVG(has_condition='Yes'),3) AS any_condition,
  ROUND(AVG(mental_health_condition='Burnout'),3) AS burnout
FROM remote_work GROUP BY sleep_quality
UNION ALL
SELECT 'Physical activity', CAST(physical_activity AS CHAR),
  CASE physical_activity WHEN 'None' THEN 1 WHEN 'Weekly' THEN 2 ELSE 3 END,
  COUNT(*), ROUND(AVG(stress_level='High'),3), ROUND(AVG(has_condition='Yes'),3),
  ROUND(AVG(mental_health_condition='Burnout'),3)
FROM remote_work GROUP BY physical_activity
UNION ALL
SELECT 'Resources', CAST(access_to_mental_health_resources AS CHAR),
  CASE access_to_mental_health_resources WHEN 'No' THEN 1 ELSE 2 END,
  COUNT(*), ROUND(AVG(stress_level='High'),3), ROUND(AVG(has_condition='Yes'),3),
  ROUND(AVG(mental_health_condition='Burnout'),3)
FROM remote_work GROUP BY access_to_mental_health_resources
UNION ALL
SELECT 'Company support', CAST(company_support_for_remote_work AS CHAR),
  company_support_for_remote_work,
  COUNT(*), ROUND(AVG(stress_level='High'),3), ROUND(AVG(has_condition='Yes'),3),
  ROUND(AVG(mental_health_condition='Burnout'),3)
FROM remote_work GROUP BY company_support_for_remote_work
UNION ALL
SELECT 'Work hours', CAST(work_load_band AS CHAR),
  CASE work_load_band WHEN 'Under 40' THEN 1 WHEN '40-50' THEN 2 ELSE 3 END,
  COUNT(*), ROUND(AVG(stress_level='High'),3), ROUND(AVG(has_condition='Yes'),3),
  ROUND(AVG(mental_health_condition='Burnout'),3)
FROM remote_work GROUP BY work_load_band
UNION ALL
SELECT 'Isolation', CAST(isolation_level AS CHAR),
  CASE isolation_level WHEN 'High' THEN 1 WHEN 'Moderate' THEN 2 ELSE 3 END,
  COUNT(*), ROUND(AVG(stress_level='High'),3), ROUND(AVG(has_condition='Yes'),3),
  ROUND(AVG(mental_health_condition='Burnout'),3)
FROM remote_work GROUP BY isolation_level;