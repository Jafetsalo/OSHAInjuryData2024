ALTER TABLE company ADD CONSTRAINT company_ein_unique UNIQUE (ein);
ALTER TABLE city ADD CONSTRAINT city_zip_unique UNIQUE (zip_code);
ALTER TABLE job ADD CONSTRAINT job_desc_unique UNIQUE (job_description);
ALTER TABLE establishment ADD CONSTRAINT est_unique UNIQUE (company_id, establishment_name);



ALTER TABLE job ALTER COLUMN soc_description TYPE VARCHAR(1000);
ALTER TABLE incident ALTER COLUMN new_nar_what_happened TYPE VARCHAR(2000);
ALTER TABLE incident ALTER COLUMN new_nar_injury_illness TYPE VARCHAR(1000);
ALTER TABLE incident ALTER COLUMN new_nar_object_substance TYPE VARCHAR(1000);
ALTER TABLE incident ALTER COLUMN new_incident_description TYPE VARCHAR(1000);
ALTER TABLE incident ALTER COLUMN new_incident_location TYPE VARCHAR(1000);
ALTER TABLE incident ALTER COLUMN new_nar_before_incident TYPE VARCHAR(1000);
ALTER TABLE incident ALTER COLUMN new_incident_description TYPE VARCHAR(1000);
ALTER TABLE incident ALTER COLUMN new_incident_description TYPE VARCHAR(1000);





-- ==========================================
-- 1. INSERT INTO city
-- ==========================================
INSERT INTO city (city, state, zip_code)
SELECT DISTINCT
    TRIM(city),
    TRIM(state),
    TRIM(zip_code)
FROM raw_injury_data
WHERE city IS NOT NULL AND TRIM(city) <> ''
ON CONFLICT DO NOTHING;

-- ==========================================
-- 2. INSERT INTO company
-- ==========================================
INSERT INTO company (company_name, ein)
SELECT DISTINCT
    TRIM(company_name),
    CASE 
        WHEN TRIM(CAST(ein AS TEXT)) ~ '^[0-9]+$' THEN CAST(ein AS INT)
        ELSE NULL
    END
FROM raw_injury_data
WHERE company_name IS NOT NULL AND TRIM(company_name) <> ''
ON CONFLICT (ein) DO NOTHING;

-- ==========================================
-- 3. INSERT INTO establishment
-- ==========================================
INSERT INTO establishment (
    company_id, city_id, establishment_name, street_address,
    naics_code, naics_year, industry_description,
    establishment_type, size, annual_average_employees, total_hours_worked
)
SELECT DISTINCT
    c.company_id,
    ci.city_id,
    TRIM(r.establishment_name),
    TRIM(r.street_address),
    CASE WHEN TRIM(CAST(r.naics_code AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.naics_code AS INT) ELSE NULL END,
    CASE WHEN TRIM(CAST(r.naics_year AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.naics_year AS INT) ELSE NULL END,
    TRIM(r.industry_description),
    CASE WHEN TRIM(CAST(r.establishment_type AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.establishment_type AS INT) ELSE NULL END,
    CASE WHEN TRIM(CAST(r.size AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.size AS INT) ELSE NULL END,
    CASE WHEN TRIM(CAST(r.annual_average_employees AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.annual_average_employees AS INT) ELSE NULL END,
    CASE WHEN TRIM(CAST(r.total_hours_worked AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.total_hours_worked AS BIGINT) ELSE NULL END
FROM raw_injury_data r
JOIN company c ON c.ein = (
    CASE 
        WHEN TRIM(CAST(r.ein AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.ein AS INT)
        ELSE NULL
    END
)
JOIN city ci ON ci.zip_code = TRIM(r.zip_code)
WHERE r.establishment_name IS NOT NULL AND TRIM(r.establishment_name) <> ''
ON CONFLICT DO NOTHING;








-- ==========================================
-- 3. INSERT INTO establishment (FIXED)
-- ==========================================
INSERT INTO establishment (
    company_id, city_id, establishment_name, street_address,
    naics_code, naics_year, industry_description,
    establishment_type, size, annual_average_employees, total_hours_worked
)
SELECT DISTINCT
    c.company_id,
    ci.city_id,
    TRIM(r.establishment_name),
    TRIM(r.street_address),
    CASE WHEN TRIM(CAST(r.naics_code AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.naics_code AS INT) ELSE NULL END,
    CASE WHEN TRIM(CAST(r.naics_year AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.naics_year AS INT) ELSE NULL END,
    TRIM(r.industry_description),
    CASE WHEN TRIM(CAST(r.establishment_type AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.establishment_type AS INT) ELSE NULL END,
    CASE WHEN TRIM(CAST(r.size AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.size AS INT) ELSE NULL END,
    CASE WHEN TRIM(CAST(r.annual_average_employees AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.annual_average_employees AS INT) ELSE NULL END,
    CASE WHEN TRIM(CAST(r.total_hours_worked AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.total_hours_worked AS BIGINT) ELSE NULL END
FROM raw_injury_data r
JOIN company c ON c.ein = (
    CASE 
        WHEN TRIM(CAST(r.ein AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.ein AS INT)
        ELSE NULL
    END
)
JOIN city ci ON ci.zip_code = TRIM(CAST(r.zip_code AS TEXT))  -- ✅ Fixed cast
WHERE r.establishment_name IS NOT NULL AND TRIM(r.establishment_name) <> ''
ON CONFLICT DO NOTHING;









-- ==========================================
-- 4. INSERT INTO job
-- ==========================================
INSERT INTO job (
    job_description, soc_code, soc_description, soc_probability, soc_reviewed
)
SELECT DISTINCT
    TRIM(job_description),
    TRIM(soc_code),
    TRIM(soc_description),
    CASE WHEN TRIM(CAST(soc_probability AS TEXT)) ~ '^[0-9.]+$' THEN CAST(soc_probability AS NUMERIC(12,8)) ELSE NULL END,
    CASE WHEN TRIM(CAST(soc_reviewed AS TEXT)) ~ '^[0-9]+$' THEN CAST(soc_reviewed AS INT) ELSE NULL END
FROM raw_injury_data
WHERE job_description IS NOT NULL AND TRIM(job_description) <> ''
ON CONFLICT DO NOTHING;



-- ==========================================
-- 5. INSERT INTO incident (FIXED TIMESTAMP PARSING)
-- ==========================================
INSERT INTO incident (
    establishment_id, job_id, case_number, date_of_incident, incident_outcome,
    dafw_num_away, djtr_num_tr, type_of_incident,
    time_started_work, time_of_incident, time_unknown,
    date_of_death, new_incident_location, new_incident_description,
    new_nar_before_incident, new_nar_what_happened, new_nar_injury_illness,
    new_nar_object_substance, created_timestamp, year_filing_for
)
SELECT
    e.establishment_id,
    j.job_id,
    TRIM(r.case_number),
    TO_DATE(NULLIF(TRIM(r.date_of_incident), ''), 'MM/DD/YYYY'),
    CASE WHEN TRIM(CAST(r.incident_outcome AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.incident_outcome AS INT) ELSE NULL END,
    CASE WHEN TRIM(CAST(r.dafw_num_away AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.dafw_num_away AS INT) ELSE NULL END,
    CASE WHEN TRIM(CAST(r.djtr_num_tr AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.djtr_num_tr AS INT) ELSE NULL END,
    CASE WHEN TRIM(CAST(r.type_of_incident AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.type_of_incident AS INT) ELSE NULL END,
    NULLIF(TRIM(r.time_started_work), '')::TIME,
    NULLIF(TRIM(r.time_of_incident), '')::TIME,
    CASE WHEN TRIM(CAST(r.time_unknown AS TEXT)) IN ('1', 't', 'true', 'yes') THEN TRUE ELSE FALSE END,
    CASE 
		WHEN TRIM(r.date_of_death) ~ '^[0-9]{2}[A-Z]{3}[0-9]{2}:[0-9]{2}:[0-9]{2}:[0-9]{2}$'
		THEN TO_TIMESTAMP(TRIM(r.date_of_death), 'DDMONYY:HH24:MI:SS')::DATE
		ELSE NULL 
	END,
    TRIM(r.new_incident_location),
    TRIM(r.new_incident_description),
    TRIM(r.new_nar_before_incident),
    TRIM(r.new_nar_what_happened),
    TRIM(r.new_nar_injury_illness),
    TRIM(r.new_nar_object_substance),
    CASE 
        WHEN TRIM(r.created_timestamp) ~ '^[0-9]{2}[A-Z]{3}[0-9]{2}:[0-9]{2}:[0-9]{2}:[0-9]{2}$'
        THEN TO_TIMESTAMP(TRIM(r.created_timestamp), 'DDMONYY:HH24:MI:SS')
        ELSE NULL
    END,
    CASE WHEN TRIM(CAST(r.year_filing_for AS TEXT)) ~ '^[0-9]+$' THEN CAST(r.year_filing_for AS INT) ELSE NULL END
FROM raw_injury_data r
JOIN establishment e ON e.establishment_name = TRIM(r.establishment_name)
JOIN job j ON j.job_description = TRIM(r.job_description)
ON CONFLICT DO NOTHING;

