CREATE TABLE Agency(
    agency_code SMALLINT PRIMARY KEY,
    agency_name TEXT,
    agency_abbr TEXT
);

CREATE TABLE Loan_Type(
    loan_type SMALLINT PRIMARY KEY,
    loan_type_name TEXT
);

CREATE TABLE Property_Type(
    property_type SMALLINT PRIMARY KEY,
    property_type_name TEXT
);

CREATE TABLE Loan_Purpose(
    loan_purpose SMALLINT PRIMARY KEY,
    loan_purpose_name TEXT
);

CREATE TABLE Preapproval(
    preapproval SMALLINT PRIMARY KEY,
    preapproval_name TEXT
);

CREATE TABLE Owner_Occupancy(
    owner_occupancy SMALLINT PRIMARY KEY,
    owner_occupancy_name TEXT
);

CREATE TABLE Action_Taken(
    action_taken SMALLINT PRIMARY KEY,
    action_taken_name TEXT
);

CREATE TABLE Purchaser_Type(
    purchaser_type SMALLINT PRIMARY KEY,
    purchaser_type_name TEXT
);

CREATE TABLE HOEPA_Status(
    hoepa_status SMALLINT PRIMARY KEY,
    hoepa_status_name TEXT
);

CREATE TABLE Lien_Status(
    lien_status SMALLINT PRIMARY KEY,
    lien_status_name TEXT
);

CREATE TABLE Edit_Status(
    edit_status SMALLINT PRIMARY KEY,
    edit_status_name TEXT
);

CREATE TABLE Denial_Reason(
    denial_reason_code SMALLINT PRIMARY KEY,
    denial_reason_name TEXT
);

CREATE TABLE Ethnicity(
    ethnicity_code SMALLINT PRIMARY KEY,
    ethnicity_name TEXT
);

CREATE TABLE Race(
    race_code SMALLINT PRIMARY KEY,
    race_name TEXT
);

CREATE TABLE Sex(
    sex_code SMALLINT PRIMARY KEY,
    sex_name TEXT
);

CREATE TABLE State(
    state_code SMALLINT PRIMARY KEY,
    state_name TEXT,
    state_abbr TEXT
);

CREATE TABLE County(
    county_code INT PRIMARY KEY,
    county_name TEXT,
    state_code SMALLINT REFERENCES State(state_code)
);

CREATE TABLE Msamd(
    msamd INT PRIMARY KEY,
    msamd_name TEXT
);

CREATE TABLE Location(
    location_id SERIAL PRIMARY KEY,
    msamd INT REFERENCES Msamd(msamd),
    state_code SMALLINT REFERENCES State(state_code),
    county_code INT REFERENCES County(county_code),
    census_tract_number NUMERIC,
    population INT,
    minority_population NUMERIC,
    hud_median_family_income INT,
    tract_to_msamd_income NUMERIC,
    number_of_owner_occupied_units INT,
    number_of_1_to_4_family_units INT
);

CREATE TABLE Applicant(
    applicant_id INT PRIMARY KEY,
    applicant_income_000s INT,
    applicant_ethnicity SMALLINT REFERENCES Ethnicity(ethnicity_code),
    applicant_sex SMALLINT REFERENCES Sex(sex_code)
);

CREATE TABLE Co_Applicant(
    co_applicant_id INT PRIMARY KEY,
    co_applicant_ethnicity SMALLINT REFERENCES Ethnicity(ethnicity_code),
    co_applicant_sex SMALLINT REFERENCES Sex(sex_code)
);

CREATE TABLE Applicant_Race(
    applicant_id INT REFERENCES Applicant(applicant_id),
    race_code SMALLINT REFERENCES Race(race_code),
    race_order SMALLINT,
    PRIMARY KEY (applicant_id, race_code, race_order)
);

CREATE TABLE Co_Applicant_Race(
    co_applicant_id INT REFERENCES Co_Applicant(co_applicant_id),
    race_code SMALLINT REFERENCES Race(race_code),
    race_order SMALLINT,
    PRIMARY KEY (co_applicant_id, race_code, race_order)
);

CREATE TABLE Loan_Application(
    application_id INT PRIMARY KEY,
    respondent_id TEXT,
    as_of_year SMALLINT,
    sequence_number INT,
    loan_amount_000s INT,
    applicant_income_000s INT,
    rate_spread NUMERIC,
    application_date_indicator SMALLINT,
    denial_reason_1 SMALLINT REFERENCES Denial_Reason(denial_reason_code),
    denial_reason_2 SMALLINT REFERENCES Denial_Reason(denial_reason_code),
    denial_reason_3 SMALLINT REFERENCES Denial_Reason(denial_reason_code),
    agency_code SMALLINT REFERENCES Agency(agency_code),
    loan_type SMALLINT REFERENCES Loan_Type(loan_type),
    property_type SMALLINT REFERENCES Property_Type(property_type),
    loan_purpose SMALLINT REFERENCES Loan_Purpose(loan_purpose),
    owner_occupancy SMALLINT REFERENCES Owner_Occupancy(owner_occupancy),
    preapproval SMALLINT REFERENCES Preapproval(preapproval),
    action_taken SMALLINT REFERENCES Action_Taken(action_taken),
    purchaser_type SMALLINT REFERENCES Purchaser_Type(purchaser_type),
    hoepa_status SMALLINT REFERENCES HOEPA_Status(hoepa_status),
    lien_status SMALLINT REFERENCES Lien_Status(lien_status),
    edit_status SMALLINT REFERENCES Edit_Status(edit_status),
    location_id INT REFERENCES Location(location_id),
    applicant_id INT REFERENCES Applicant(applicant_id),
    co_applicant_id INT REFERENCES Co_Applicant(co_applicant_id)
);


INSERT INTO Agency(agency_code, agency_name, agency_abbr)
SELECT DISTINCT NULLIF(agency_code, '')::SMALLINT, agency_name, agency_abbr
FROM Preliminary
WHERE agency_code IS NOT NULL AND agency_code <> '';

INSERT INTO Loan_Type(loan_type, loan_type_name)
SELECT DISTINCT NULLIF(loan_type, '')::SMALLINT, loan_type_name
FROM Preliminary
WHERE loan_type IS NOT NULL AND loan_type <> '';

INSERT INTO Property_Type(property_type, property_type_name)
SELECT DISTINCT NULLIF(property_type, '')::SMALLINT, property_type_name
FROM Preliminary
WHERE property_type IS NOT NULL AND property_type <> '';

INSERT INTO Loan_Purpose(loan_purpose, loan_purpose_name)
SELECT DISTINCT NULLIF(loan_purpose, '')::SMALLINT, loan_purpose_name
FROM Preliminary
WHERE loan_purpose IS NOT NULL AND loan_purpose <> '';

INSERT INTO Preapproval(preapproval, preapproval_name)
SELECT DISTINCT NULLIF(preapproval, '')::SMALLINT, preapproval_name
FROM Preliminary
WHERE preapproval IS NOT NULL AND preapproval <> '';

INSERT INTO Owner_Occupancy(owner_occupancy, owner_occupancy_name)
SELECT DISTINCT NULLIF(owner_occupancy, '')::SMALLINT, owner_occupancy_name
FROM Preliminary
WHERE owner_occupancy IS NOT NULL AND owner_occupancy <> '';

INSERT INTO Action_Taken(action_taken, action_taken_name)
SELECT DISTINCT NULLIF(action_taken, '')::SMALLINT, action_taken_name
FROM Preliminary
WHERE action_taken IS NOT NULL AND action_taken <> '';

INSERT INTO Purchaser_Type(purchaser_type, purchaser_type_name)
SELECT DISTINCT NULLIF(purchaser_type, '')::SMALLINT, purchaser_type_name
FROM Preliminary
WHERE purchaser_type IS NOT NULL AND purchaser_type <> '';

INSERT INTO HOEPA_Status(hoepa_status, hoepa_status_name)
SELECT DISTINCT NULLIF(hoepa_status, '')::SMALLINT, hoepa_status_name
FROM Preliminary
WHERE hoepa_status IS NOT NULL AND hoepa_status <> '';

INSERT INTO Lien_Status(lien_status, lien_status_name)
SELECT DISTINCT NULLIF(lien_status, '')::SMALLINT, lien_status_name
FROM Preliminary
WHERE lien_status IS NOT NULL AND lien_status <> '';

INSERT INTO Edit_Status(edit_status, edit_status_name)
SELECT DISTINCT NULLIF(edit_status, '')::SMALLINT, edit_status_name
FROM Preliminary
WHERE edit_status IS NOT NULL AND edit_status <> '';

INSERT INTO Denial_Reason(denial_reason_code, denial_reason_name)
SELECT DISTINCT NULLIF(denial_code, '')::SMALLINT, denial_name
FROM (
    SELECT denial_reason_1 AS denial_code, denial_reason_name_1 AS denial_name FROM Preliminary
    UNION SELECT denial_reason_2, denial_reason_name_2 FROM Preliminary
    UNION SELECT denial_reason_3, denial_reason_name_3 FROM Preliminary
) d
WHERE denial_code IS NOT NULL AND denial_code <> '';

INSERT INTO Ethnicity(ethnicity_code, ethnicity_name)
SELECT DISTINCT NULLIF(ethnicity_code, '')::SMALLINT, ethnicity_name
FROM (
    SELECT applicant_ethnicity AS ethnicity_code, applicant_ethnicity_name AS ethnicity_name FROM Preliminary
    UNION SELECT co_applicant_ethnicity, co_applicant_ethnicity_name FROM Preliminary
) e
WHERE ethnicity_code IS NOT NULL AND ethnicity_code <> '';

INSERT INTO Sex(sex_code, sex_name)
SELECT DISTINCT NULLIF(sex_code, '')::SMALLINT, sex_name
FROM (
    SELECT applicant_sex AS sex_code, applicant_sex_name AS sex_name FROM Preliminary
    UNION SELECT co_applicant_sex, co_applicant_sex_name FROM Preliminary
) s
WHERE sex_code IS NOT NULL AND sex_code <> '';

INSERT INTO Race(race_code, race_name)
SELECT DISTINCT NULLIF(race_code, '')::SMALLINT, race_name
FROM (
    SELECT applicant_race_1 AS race_code, applicant_race_name_1 AS race_name FROM Preliminary
    UNION SELECT applicant_race_2, applicant_race_name_2 FROM Preliminary
    UNION SELECT applicant_race_3, applicant_race_name_3 FROM Preliminary
    UNION SELECT applicant_race_4, applicant_race_name_4 FROM Preliminary
    UNION SELECT applicant_race_5, applicant_race_name_5 FROM Preliminary
    UNION SELECT co_applicant_race_1, co_applicant_race_name_1 FROM Preliminary
    UNION SELECT co_applicant_race_2, co_applicant_race_name_2 FROM Preliminary
    UNION SELECT co_applicant_race_3, co_applicant_race_name_3 FROM Preliminary
    UNION SELECT co_applicant_race_4, co_applicant_race_name_4 FROM Preliminary
    UNION SELECT co_applicant_race_5, co_applicant_race_name_5 FROM Preliminary
) r
WHERE race_code IS NOT NULL AND race_code <> '';

INSERT INTO State(state_code, state_name, state_abbr)
SELECT DISTINCT NULLIF(state_code, '')::SMALLINT, state_name, state_abbr
FROM Preliminary
WHERE state_code IS NOT NULL AND state_code <> '';

INSERT INTO County(county_code, county_name, state_code)
SELECT DISTINCT NULLIF(county_code, '')::INT, county_name, NULLIF(state_code, '')::SMALLINT
FROM Preliminary
WHERE county_code IS NOT NULL AND county_code <> '';

INSERT INTO Msamd(msamd, msamd_name)
SELECT DISTINCT NULLIF(msamd, '')::INT, msamd_name
FROM Preliminary
WHERE msamd IS NOT NULL AND msamd <> '';

INSERT INTO Location(
    msamd,
    state_code,
    county_code,
    census_tract_number,
    population,
    minority_population,
    hud_median_family_income,
    tract_to_msamd_income,
    number_of_owner_occupied_units,
    number_of_1_to_4_family_units
)
SELECT DISTINCT
    NULLIF(msamd, '')::INT,
    NULLIF(state_code, '')::SMALLINT,
    NULLIF(county_code, '')::INT,
    NULLIF(census_tract_number, '')::NUMERIC,
    NULLIF(population, '')::INT,
    NULLIF(minority_population, '')::NUMERIC,
    NULLIF(hud_median_family_income, '')::INT,
    NULLIF(tract_to_msamd_income, '')::NUMERIC,
    NULLIF(number_of_owner_occupied_units, '')::INT,
    NULLIF(number_of_1_to_4_family_units, '')::INT
FROM Preliminary;

INSERT INTO Applicant(applicant_id, applicant_income_000s, applicant_ethnicity, applicant_sex)
SELECT
    id,
    NULLIF(applicant_income_000s, '')::INT,
    NULLIF(applicant_ethnicity, '')::SMALLINT,
    NULLIF(applicant_sex, '')::SMALLINT
FROM Preliminary;

INSERT INTO Co_Applicant(co_applicant_id, co_applicant_ethnicity, co_applicant_sex)
SELECT
    id,
    NULLIF(co_applicant_ethnicity, '')::SMALLINT,
    NULLIF(co_applicant_sex, '')::SMALLINT
FROM Preliminary;

INSERT INTO Applicant_Race(applicant_id, race_code, race_order)
SELECT id, NULLIF(applicant_race_1, '')::SMALLINT, 1 FROM Preliminary WHERE applicant_race_1 IS NOT NULL
UNION ALL SELECT id, NULLIF(applicant_race_2, '')::SMALLINT, 2 FROM Preliminary WHERE applicant_race_2 IS NOT NULL
UNION ALL SELECT id, NULLIF(applicant_race_3, '')::SMALLINT, 3 FROM Preliminary WHERE applicant_race_3 IS NOT NULL
UNION ALL SELECT id, NULLIF(applicant_race_4, '')::SMALLINT, 4 FROM Preliminary WHERE applicant_race_4 IS NOT NULL
UNION ALL SELECT id, NULLIF(applicant_race_5, '')::SMALLINT, 5 FROM Preliminary WHERE applicant_race_5 IS NOT NULL;

INSERT INTO Co_Applicant_Race(co_applicant_id, race_code, race_order)
SELECT id, NULLIF(co_applicant_race_1, '')::SMALLINT, 1 FROM Preliminary WHERE co_applicant_race_1 IS NOT NULL
UNION ALL SELECT id, NULLIF(co_applicant_race_2, '')::SMALLINT, 2 FROM Preliminary WHERE co_applicant_race_2 IS NOT NULL
UNION ALL SELECT id, NULLIF(co_applicant_race_3, '')::SMALLINT, 3 FROM Preliminary WHERE co_applicant_race_3 IS NOT NULL
UNION ALL SELECT id, NULLIF(co_applicant_race_4, '')::SMALLINT, 4 FROM Preliminary WHERE co_applicant_race_4 IS NOT NULL
UNION ALL SELECT id, NULLIF(co_applicant_race_5, '')::SMALLINT, 5 FROM Preliminary WHERE co_applicant_race_5 IS NOT NULL;

INSERT INTO Loan_Application(
    application_id,
    respondent_id,
    as_of_year,
    sequence_number,
    loan_amount_000s,
    applicant_income_000s,
    rate_spread,
    application_date_indicator,
    denial_reason_1,
    denial_reason_2,
    denial_reason_3,
    agency_code,
    loan_type,
    property_type,
    loan_purpose,
    owner_occupancy,
    preapproval,
    action_taken,
    purchaser_type,
    hoepa_status,
    lien_status,
    edit_status,
    location_id,
    applicant_id,
    co_applicant_id
)
SELECT
    p.id,
    p.respondent_id,
    NULLIF(p.as_of_year, '')::SMALLINT,
    NULLIF(p.sequence_number, '')::INT,
    NULLIF(p.loan_amount_000s, '')::INT,
    NULLIF(p.applicant_income_000s, '')::INT,
    NULLIF(p.rate_spread, '')::NUMERIC,
    NULLIF(p.application_date_indicator, '')::SMALLINT,
    NULLIF(p.denial_reason_1, '')::SMALLINT,
    NULLIF(p.denial_reason_2, '')::SMALLINT,
    NULLIF(p.denial_reason_3, '')::SMALLINT,
    NULLIF(p.agency_code, '')::SMALLINT,
    NULLIF(p.loan_type, '')::SMALLINT,
    NULLIF(p.property_type, '')::SMALLINT,
    NULLIF(p.loan_purpose, '')::SMALLINT,
    NULLIF(p.owner_occupancy, '')::SMALLINT,
    NULLIF(p.preapproval, '')::SMALLINT,
    NULLIF(p.action_taken, '')::SMALLINT,
    NULLIF(p.purchaser_type, '')::SMALLINT,
    NULLIF(p.hoepa_status, '')::SMALLINT,
    NULLIF(p.lien_status, '')::SMALLINT,
    NULLIF(p.edit_status, '')::SMALLINT,
    l.location_id,
    p.id,
    p.id
FROM Preliminary p
LEFT JOIN Location l
  ON l.msamd = NULLIF(p.msamd, '')::INT
 AND l.state_code = NULLIF(p.state_code, '')::SMALLINT
 AND l.county_code = NULLIF(p.county_code, '')::INT
 AND l.census_tract_number = NULLIF(p.census_tract_number, '')::NUMERIC;
