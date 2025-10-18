-- ==========================
-- COMPANY TABLE
-- ==========================
CREATE TABLE company (
    company_id SERIAL PRIMARY KEY,
    company_name VARCHAR(255) NOT NULL,
    ein INT UNIQUE
);

-- ==========================
-- CITY TABLE
-- ==========================
CREATE TABLE city (
    city_id SERIAL PRIMARY KEY,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(50),
    zip_code VARCHAR(15)
);

-- ==========================
-- ESTABLISHMENT TABLE
-- ==========================
CREATE TABLE establishment (
    establishment_id SERIAL PRIMARY KEY,
    company_id INT REFERENCES company(company_id) ON DELETE CASCADE,
    city_id INT REFERENCES city(city_id) ON DELETE CASCADE,
    establishment_name VARCHAR(255),
    street_address VARCHAR(255),
    naics_code INT,
    naics_year INT,
    industry_description VARCHAR(255),
    establishment_type INT,
    size INT,
    annual_average_employees INT,
    total_hours_worked BIGINT
);

-- ==========================
-- JOB TABLE
-- ==========================
CREATE TABLE job (
    job_id SERIAL PRIMARY KEY,
    job_description VARCHAR(255),
    soc_code VARCHAR(20),
    soc_description VARCHAR(255),
    soc_probability NUMERIC(12,8),
    soc_reviewed INT
);

-- ==========================
-- INCIDENT TABLE
-- ==========================
CREATE TABLE incident (
    incident_id SERIAL PRIMARY KEY,
    establishment_id INT REFERENCES establishment(establishment_id) ON DELETE CASCADE,
    job_id INT REFERENCES job(job_id) ON DELETE SET NULL,
    case_number VARCHAR(50),
    date_of_incident DATE,
    incident_outcome INT,
    dafw_num_away INT,
    djtr_num_tr INT,
    type_of_incident INT,
    time_started_work TIME,
    time_of_incident TIME,
    time_unknown BOOLEAN,
    date_of_death DATE,
    new_incident_location VARCHAR(255),
    new_incident_description VARCHAR(255),
    new_nar_before_incident VARCHAR(255),
    new_nar_what_happened VARCHAR(255),
    new_nar_injury_illness VARCHAR(255),
    new_nar_object_substance VARCHAR(255),
    created_timestamp TIMESTAMP,
    year_filing_for INT
);