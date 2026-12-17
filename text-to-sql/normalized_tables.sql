-- === creating tables and stuff ===

-- === Dependency Tables ===
-- METHODOLOGY :
--   any columns with text will be defaulted to VARCHAR(100) since they seem to vary A LOT
--   SMALLINTS for attributes with columns that have really only 1 digits
--   NUMERIC for decimals
--   INTEGER for any number that is more than 1-2 digits

-- these tables were created based on a updated functional dependency (actually canonical form) sets from part #1
CREATE TABLE Agency (
    agency_code SMALLINT PRIMARY KEY,
    agency_abbr VARCHAR(100),
    agency_name VARCHAR(100)
);

CREATE TABLE State (
    state_code INTEGER PRIMARY KEY,
    state_abbr VARCHAR(100),
    state_name VARCHAR(100)
);

CREATE TABLE County (
    county_code INTEGER PRIMARY KEY,
    county_name VARCHAR(100)
);

CREATE TABLE MSAMD (
    msamd INTEGER PRIMARY KEY,
    msamd_name VARCHAR(100)
);

CREATE TABLE LoanType (
    loan_type SMALLINT PRIMARY KEY,
    loan_type_name VARCHAR(100)
);

CREATE TABLE PropertyType (
    property_type SMALLINT PRIMARY KEY,
    property_type_name VARCHAR(100)
);

CREATE TABLE LoanPurpose (
    loan_purpose SMALLINT PRIMARY KEY,
    loan_purpose_name VARCHAR(100)
);

CREATE TABLE HOEPAStatus (
    hoepa_status SMALLINT PRIMARY KEY,
    hoepa_status_name VARCHAR(100)
);

CREATE TABLE LienStatus (
    lien_status SMALLINT PRIMARY KEY,
    lien_status_name VARCHAR(100)
);

CREATE TABLE ActionTaken (
    action_taken SMALLINT PRIMARY KEY,
    action_taken_name VARCHAR(100)
);

CREATE TABLE Preapproval (
    preapproval SMALLINT PRIMARY KEY,
    preapproval_name VARCHAR(100)
);

CREATE TABLE PurchaserType (
    purchaser_type SMALLINT PRIMARY KEY,
    purchaser_type_name VARCHAR(100)
);

CREATE TABLE Ethnicity (
    applicant_ethnicity SMALLINT PRIMARY KEY,
    applicant_ethnicity_name VARCHAR(100)
);

CREATE TABLE CoEthnicity (
    co_applicant_ethnicity SMALLINT PRIMARY KEY,
    co_applicant_ethnicity_name VARCHAR(100)
);

CREATE TABLE Sex (
    applicant_sex SMALLINT PRIMARY KEY,
    applicant_sex_name VARCHAR(100)
);

CREATE TABLE CoSex (
    co_applicant_sex SMALLINT PRIMARY KEY,
    co_applicant_sex_name VARCHAR(100)
);

-- we have to combine all the races into one, previous implementation was incorrect according to project instructions
-- also have to split this into race(applicant) and race(coapplicant)
CREATE TABLE Race (
    race_code SMALLINT PRIMARY KEY,
    race_name VARCHAR(100)
);

-- i forgot about this oops
CREATE TABLE OwnerOccupancy (
    owner_occupancy SMALLINT PRIMARY KEY,
    owner_occupancy_name VARCHAR(100)
);

-- === Main Tables ===

CREATE TABLE Respondent (
    respondent_id VARCHAR(100) PRIMARY KEY,
    agency_code SMALLINT REFERENCES Agency(agency_code)
);

CREATE TABLE Location (
    location_id INTEGER PRIMARY KEY,
    population INTEGER,
    minority_population NUMERIC,
    hud_median_family_income INTEGER,
    tract_to_msamd_income NUMERIC,
    number_of_owner_occupied_units INTEGER,
    number_of_1_to_4_family_units INTEGER,
    state_code INTEGER REFERENCES State(state_code),
    county_code INTEGER REFERENCES County(county_code),
    msamd INTEGER REFERENCES MSAMD(msamd),
    census_tract_number NUMERIC(6,2)
);

CREATE TABLE Application (
    loan_application_id INTEGER PRIMARY KEY,
    purchaser_type SMALLINT REFERENCES PurchaserType(purchaser_type),
    preapproval SMALLINT REFERENCES Preapproval(preapproval),
    action_taken SMALLINT REFERENCES ActionTaken(action_taken)
);

CREATE TABLE Loan (
    loan_id INTEGER PRIMARY KEY,
    as_of_year INTEGER,
    loan_type SMALLINT REFERENCES LoanType(loan_type),
    property_type SMALLINT REFERENCES PropertyType(property_type),
    loan_purpose SMALLINT REFERENCES LoanPurpose(loan_purpose),
    owner_occupancy SMALLINT REFERENCES OwnerOccupancy(owner_occupancy),
    loan_amount_000s INTEGER,
    rate_spread NUMERIC(4,2),
    hoepa_status SMALLINT REFERENCES HOEPAStatus(hoepa_status),
    lien_status SMALLINT REFERENCES LienStatus(lien_status),
    respondent_id VARCHAR(100) REFERENCES Respondent(respondent_id),
    loan_application_id INTEGER REFERENCES Application(loan_application_id),
    location_id INTEGER REFERENCES Location(location_id)
);

CREATE TABLE Applicant (
    applicant_id INTEGER PRIMARY KEY,
    applicant_ethnicity SMALLINT REFERENCES Ethnicity(applicant_ethnicity),
    co_applicant_ethnicity SMALLINT REFERENCES CoEthnicity(co_applicant_ethnicity),
    applicant_sex SMALLINT REFERENCES Sex(applicant_sex),
    co_applicant_sex SMALLINT REFERENCES CoSex(co_applicant_sex),
    applicant_income_000s INTEGER,
    loan_id INTEGER REFERENCES Loan(loan_id)
);

-- because i got this wrong and didnt read the instructions properly the first time around
CREATE TABLE ApplicantRace_A (
    applicant_id INTEGER NOT NULL REFERENCES Applicant(applicant_id),
    rank SMALLINT NOT NULL CHECK (rank BETWEEN 1 AND 5),
    race_code SMALLINT NOT NULL REFERENCES Race(race_code),
     PRIMARY KEY (applicant_id, rank)
);

-- the coapplicant version that includes all 1-5 columns
-- honestly can probably get rid of 4-5 because those are always null in given dataset but whatever
CREATE TABLE ApplicantRace_C (
    applicant_id INTEGER NOT NULL REFERENCES Applicant(applicant_id),
    rank SMALLINT NOT NULL CHECK (rank BETWEEN 1 AND 5),
    race_code SMALLINT NOT NULL REFERENCES Race(race_code),
    PRIMARY KEY (applicant_id, rank)
);

-- === Null Stuff  ===

-- checkhed through dataset, these attributes are completely null for whatever reason
CREATE TABLE NullAttributes (
    null_values_id INTEGER PRIMARY KEY,
    loan_application_id INTEGER REFERENCES Application(loan_application_id),
    applicant_race_name_4 VARCHAR(100),
    applicant_race_4 SMALLINT,
    applicant_race_name_5 VARCHAR(100),
    applicant_race_5 SMALLINT,
    co_applicant_race_name_4 VARCHAR(100),
    co_applicant_race_4 SMALLINT,
    co_applicant_race_name_5 VARCHAR(100),
    co_applicant_race_5 SMALLINT,
    denial_reason_name_1 VARCHAR(100),
    denial_reason_1 SMALLINT,
    denial_reason_name_2 VARCHAR(100),
    denial_reason_2 SMALLINT,
    denial_reason_name_3 VARCHAR(100),
    denial_reason_3 SMALLINT,
    edit_status_name VARCHAR(100),
    edit_status SMALLINT,
    sequence_number INTEGER,
    application_date_indicator VARCHAR(100)
);

-- transactions starting from here because things get super messy fast
-- === Cleaning ===
BEGIN;

    -- deleting random header stuff because they copied over for some reason and broke everything
    DELETE FROM Preliminary
    WHERE
        -- trim gets rid of trailing and leading whitespace, just to be sure this was a headache
        TRIM(as_of_year) = 'as_of_year' OR
        TRIM(respondent_id) = 'respondent_id' OR
        TRIM(agency_name) = 'agency_name' OR
        TRIM(agency_abbr) = 'agency_abbr' OR
        TRIM(agency_code) = 'agency_code' OR
        TRIM(loan_type_name) = 'loan_type_name' OR
        TRIM(loan_type) = 'loan_type' OR
        TRIM(property_type_name) = 'property_type_name' OR
        TRIM(property_type) = 'property_type' OR
        TRIM(loan_purpose_name) = 'loan_purpose_name' OR
        TRIM(loan_purpose) = 'loan_purpose' OR
        TRIM(owner_occupancy_name) = 'owner_occupancy_name' OR
        TRIM(owner_occupancy) = 'owner_occupancy' OR
        TRIM(loan_amount_000s) = 'loan_amount_000s' OR
        TRIM(preapproval_name) = 'preapproval_name' OR
        TRIM(preapproval) = 'preapproval' OR
        TRIM(action_taken_name) = 'action_taken_name' OR
        TRIM(action_taken) = 'action_taken' OR
        TRIM(msamd_name) = 'msamd_name' OR
        TRIM(msamd) = 'msamd' OR
        TRIM(state_name) = 'state_name' OR
        TRIM(state_abbr) = 'state_abbr' OR
        TRIM(state_code) = 'state_code' OR
        TRIM(county_name) = 'county_name' OR
        TRIM(county_code) = 'county_code' OR
        TRIM(census_tract_number) = 'census_tract_number' OR
        TRIM(applicant_ethnicity_name) = 'applicant_ethnicity_name' OR
        TRIM(applicant_ethnicity) = 'applicant_ethnicity' OR
        TRIM(co_applicant_ethnicity_name) = 'co_applicant_ethnicity_name' OR
        TRIM(co_applicant_ethnicity) = 'co_applicant_ethnicity' OR
        TRIM(applicant_race_name_1) = 'applicant_race_name_1' OR
        TRIM(applicant_race_1) = 'applicant_race_1' OR
        TRIM(applicant_race_name_2) = 'applicant_race_name_2' OR
        TRIM(applicant_race_2) = 'applicant_race_2' OR
        TRIM(applicant_race_name_3) = 'applicant_race_name_3' OR
        TRIM(applicant_race_3) = 'applicant_race_3' OR
        TRIM(applicant_race_name_4) = 'applicant_race_name_4' OR
        TRIM(applicant_race_4) = 'applicant_race_4' OR
        TRIM(applicant_race_name_5) = 'applicant_race_name_5' OR
        TRIM(applicant_race_5) = 'applicant_race_5' OR
        TRIM(co_applicant_race_name_1) = 'co_applicant_race_name_1' OR
        TRIM(co_applicant_race_1) = 'co_applicant_race_1' OR
        TRIM(co_applicant_race_name_2) = 'co_applicant_race_name_2' OR
        TRIM(co_applicant_race_2) = 'co_applicant_race_2' OR
        TRIM(co_applicant_race_name_3) = 'co_applicant_race_name_3' OR
        TRIM(co_applicant_race_3) = 'co_applicant_race_3' OR
        TRIM(co_applicant_race_name_4) = 'co_applicant_race_name_4' OR
        TRIM(co_applicant_race_4) = 'co_applicant_race_4' OR
        TRIM(co_applicant_race_name_5) = 'co_applicant_race_name_5' OR
        TRIM(co_applicant_race_5) = 'co_applicant_race_5' OR
        TRIM(applicant_sex_name) = 'applicant_sex_name' OR
        TRIM(applicant_sex) = 'applicant_sex' OR
        TRIM(co_applicant_sex_name) = 'co_applicant_sex_name' OR
        TRIM(co_applicant_sex) = 'co_applicant_sex' OR
        TRIM(applicant_income_000s) = 'applicant_income_000s' OR
        TRIM(purchaser_type_name) = 'purchaser_type_name' OR
        TRIM(purchaser_type) = 'purchaser_type' OR
        TRIM(denial_reason_name_1) = 'denial_reason_name_1' OR
        TRIM(denial_reason_1) = 'denial_reason_1' OR
        TRIM(denial_reason_name_2) = 'denial_reason_name_2' OR
        TRIM(denial_reason_2) = 'denial_reason_2' OR
        TRIM(denial_reason_name_3) = 'denial_reason_name_3' OR
        TRIM(denial_reason_3) = 'denial_reason_3' OR
        TRIM(rate_spread) = 'rate_spread' OR
        TRIM(hoepa_status_name) = 'hoepa_status_name' OR
        TRIM(hoepa_status) = 'hoepa_status' OR
        TRIM(lien_status_name) = 'lien_status_name' OR
        TRIM(lien_status) = 'lien_status' OR
        TRIM(edit_status_name) = 'edit_status_name' OR
        TRIM(edit_status) = 'edit_status' OR
        TRIM(sequence_number) = 'sequence_number' OR
        TRIM(population) = 'population' OR
        TRIM(minority_population) = 'minority_population' OR
        TRIM(hud_median_family_income) = 'hud_median_family_income' OR
        TRIM(tract_to_msamd_income) = 'tract_to_msamd_income' OR
        TRIM(number_of_owner_occupied_units) = 'number_of_owner_occupied_units' OR
        TRIM(number_of_1_to_4_family_units) = 'number_of_1_to_4_family_units' OR
        TRIM(application_date_indicator) = 'application_date_indicator';

COMMIT;


-- moving stuff now from preliminary to here
-- thanks random redditor for informing me about NULLIF
BEGIN;

    -- Agency
    INSERT INTO Agency (agency_code, agency_abbr, agency_name)
    SELECT DISTINCT
        NULLIF(TRIM(agency_code), '')::SMALLINT,
        NULLIF(TRIM(agency_abbr), ''),
        NULLIF(TRIM(agency_name), '')
    FROM Preliminary
    WHERE NULLIF(TRIM(agency_code), '') IS NOT NULL;

    -- State
    INSERT INTO State (state_code, state_abbr, state_name)
    SELECT DISTINCT
        NULLIF(TRIM(state_code), '')::INTEGER,
        NULLIF(TRIM(state_abbr), ''),
        NULLIF(TRIM(state_name), '')
    FROM Preliminary
    WHERE NULLIF(TRIM(state_code), '') IS NOT NULL;

    -- County (FIXED: avoid duplicate county_code)
    INSERT INTO County (county_code, county_name)
    SELECT
        county_code,
        MAX(county_name) AS county_name
    FROM (
        SELECT
            NULLIF(TRIM(county_code), '')::INTEGER AS county_code,
            NULLIF(TRIM(county_name), '')         AS county_name
        FROM Preliminary
        WHERE NULLIF(TRIM(county_code), '') IS NOT NULL
    ) s
    GROUP BY county_code;

    -- MSAMD
    INSERT INTO MSAMD (msamd, msamd_name)
    SELECT DISTINCT
        NULLIF(TRIM(msamd), '')::INTEGER,
        NULLIF(TRIM(msamd_name), '')
    FROM Preliminary
    WHERE NULLIF(TRIM(msamd), '') IS NOT NULL;

    -- LoanType
    INSERT INTO LoanType (loan_type, loan_type_name)
    SELECT DISTINCT
        NULLIF(TRIM(loan_type), '')::SMALLINT,
        NULLIF(TRIM(loan_type_name), '')
    FROM Preliminary
    WHERE NULLIF(TRIM(loan_type), '') IS NOT NULL;

    -- PropertyType
    INSERT INTO PropertyType (property_type, property_type_name)
    SELECT DISTINCT
        NULLIF(TRIM(property_type), '')::SMALLINT,
        NULLIF(TRIM(property_type_name), '')
    FROM Preliminary
    WHERE NULLIF(TRIM(property_type), '') IS NOT NULL;

    -- LoanPurpose
    INSERT INTO LoanPurpose (loan_purpose, loan_purpose_name)
    SELECT DISTINCT
        NULLIF(TRIM(loan_purpose), '')::SMALLINT,
        NULLIF(TRIM(loan_purpose_name), '')
    FROM Preliminary
    WHERE NULLIF(TRIM(loan_purpose), '') IS NOT NULL;

    -- HOEPAStatus
    INSERT INTO HOEPAStatus (hoepa_status, hoepa_status_name)
    SELECT DISTINCT
        NULLIF(TRIM(hoepa_status), '')::SMALLINT,
        NULLIF(TRIM(hoepa_status_name), '')
    FROM Preliminary
    WHERE NULLIF(TRIM(hoepa_status), '') IS NOT NULL;

    -- LienStatus
    INSERT INTO LienStatus (lien_status, lien_status_name)
    SELECT DISTINCT
        NULLIF(TRIM(lien_status), '')::SMALLINT,
        NULLIF(TRIM(lien_status_name), '')
    FROM Preliminary
    WHERE NULLIF(TRIM(lien_status), '') IS NOT NULL;

    -- ActionTaken
    INSERT INTO ActionTaken (action_taken, action_taken_name)
    SELECT DISTINCT
        NULLIF(TRIM(action_taken), '')::SMALLINT,
        NULLIF(TRIM(action_taken_name), '')
    FROM Preliminary
    WHERE NULLIF(TRIM(action_taken), '') IS NOT NULL;

    -- Preapproval
    INSERT INTO Preapproval (preapproval, preapproval_name)
    SELECT DISTINCT
        NULLIF(TRIM(preapproval), '')::SMALLINT,
        NULLIF(TRIM(preapproval_name), '')
    FROM Preliminary
    WHERE NULLIF(TRIM(preapproval), '') IS NOT NULL;

    -- PurchaserType
    INSERT INTO PurchaserType (purchaser_type, purchaser_type_name)
    SELECT DISTINCT
        NULLIF(TRIM(purchaser_type), '')::SMALLINT,
        NULLIF(TRIM(purchaser_type_name), '')
    FROM Preliminary
    WHERE NULLIF(TRIM(purchaser_type), '') IS NOT NULL;

    -- OwnerOccupancy
    INSERT INTO OwnerOccupancy (owner_occupancy, owner_occupancy_name)
    SELECT DISTINCT
        TRIM(owner_occupancy)::SMALLINT,
        NULLIF(TRIM(owner_occupancy_name), '')
    FROM Preliminary
    WHERE NULLIF(TRIM(owner_occupancy), '') IS NOT NULL;

    -- Ethnicity
    INSERT INTO Ethnicity (applicant_ethnicity, applicant_ethnicity_name)
    SELECT DISTINCT
        NULLIF(TRIM(applicant_ethnicity), '')::SMALLINT,
        NULLIF(TRIM(applicant_ethnicity_name), '')
    FROM Preliminary
    WHERE NULLIF(TRIM(applicant_ethnicity), '') IS NOT NULL;

    -- CoEthnicity
    INSERT INTO CoEthnicity (co_applicant_ethnicity, co_applicant_ethnicity_name)
    SELECT DISTINCT
        NULLIF(TRIM(co_applicant_ethnicity), '')::SMALLINT,
        NULLIF(TRIM(co_applicant_ethnicity_name), '')
    FROM Preliminary
    WHERE NULLIF(TRIM(co_applicant_ethnicity), '') IS NOT NULL;

    -- Sex
    INSERT INTO Sex (applicant_sex, applicant_sex_name)
    SELECT DISTINCT
        NULLIF(TRIM(applicant_sex), '')::SMALLINT,
        NULLIF(TRIM(applicant_sex_name), '')
    FROM Preliminary
    WHERE NULLIF(TRIM(applicant_sex), '') IS NOT NULL;

    -- CoSex
    INSERT INTO CoSex (co_applicant_sex, co_applicant_sex_name)
    SELECT DISTINCT
        NULLIF(TRIM(co_applicant_sex), '')::SMALLINT,
        NULLIF(TRIM(co_applicant_sex_name), '')
    FROM Preliminary
    WHERE NULLIF(TRIM(co_applicant_sex), '') IS NOT NULL;

    -- Race
    INSERT INTO Race (race_code, race_name)
    SELECT race_code,
           MAX(race_name)
    FROM (
      SELECT NULLIF(TRIM(applicant_race_1), '')::SMALLINT AS race_code,
             NULLIF(TRIM(applicant_race_name_1), '')      AS race_name
      FROM Preliminary WHERE NULLIF(TRIM(applicant_race_1), '') IS NOT NULL
      UNION ALL
      SELECT NULLIF(TRIM(applicant_race_2), '')::SMALLINT, NULLIF(TRIM(applicant_race_name_2), '')
      FROM Preliminary WHERE NULLIF(TRIM(applicant_race_2), '') IS NOT NULL
      UNION ALL
      SELECT NULLIF(TRIM(applicant_race_3), '')::SMALLINT, NULLIF(TRIM(applicant_race_name_3), '')
      FROM Preliminary WHERE NULLIF(TRIM(applicant_race_3), '') IS NOT NULL
      UNION ALL
      SELECT NULLIF(TRIM(co_applicant_race_1), '')::SMALLINT, NULLIF(TRIM(co_applicant_race_name_1), '')
      FROM Preliminary WHERE NULLIF(TRIM(co_applicant_race_1), '') IS NOT NULL
      UNION ALL
      SELECT NULLIF(TRIM(co_applicant_race_2), '')::SMALLINT, NULLIF(TRIM(co_applicant_race_name_2), '')
      FROM Preliminary WHERE NULLIF(TRIM(co_applicant_race_2), '') IS NOT NULL
      UNION ALL
      SELECT NULLIF(TRIM(co_applicant_race_3), '')::SMALLINT, NULLIF(TRIM(co_applicant_race_name_3), '')
      FROM Preliminary WHERE NULLIF(TRIM(co_applicant_race_3), '') IS NOT NULL
    ) AS s
    GROUP BY race_code;

COMMIT;

-- now for the main tables
BEGIN;

    -- Respondent
    INSERT INTO Respondent (respondent_id, agency_code)
    SELECT
        resp_id,
        MAX(agc)::SMALLINT
    FROM (
          SELECT
                TRIM(respondent_id) AS resp_id,
                CASE WHEN TRIM(agency_code) ~ '^\d+$'
                     THEN TRIM(agency_code)::SMALLINT
                END AS agc
          FROM Preliminary
          WHERE TRIM(respondent_id) != ''
    ) s
    GROUP BY resp_id;

    -- Location
    INSERT INTO Location (
        location_id, population, minority_population, hud_median_family_income, tract_to_msamd_income, number_of_owner_occupied_units, number_of_1_to_4_family_units, state_code, county_code, msamd, census_tract_number
    )
    SELECT
        id,
        NULLIF(TRIM(population), '')::INTEGER,
        NULLIF(TRIM(minority_population), '')::NUMERIC,
        NULLIF(TRIM(hud_median_family_income), '')::INTEGER,
        NULLIF(TRIM(tract_to_msamd_income), '')::NUMERIC,
        NULLIF(TRIM(number_of_owner_occupied_units), '')::INTEGER,
        NULLIF(TRIM(number_of_1_to_4_family_units), '')::INTEGER,
        NULLIF(TRIM(state_code), '')::INTEGER,
        NULLIF(TRIM(county_code), '')::INTEGER,
        NULLIF(TRIM(msamd), '')::INTEGER,
        NULLIF(TRIM(census_tract_number), '')::NUMERIC(6,2)
    FROM Preliminary;

    -- Application
    INSERT INTO Application (loan_application_id, purchaser_type, preapproval, action_taken)
    SELECT
        id,
        NULLIF(TRIM(purchaser_type), '')::SMALLINT,
        NULLIF(TRIM(preapproval), '')::SMALLINT,
        NULLIF(TRIM(action_taken), '')::SMALLINT
    FROM Preliminary;

    -- Loan
    INSERT INTO Loan (
        loan_id, as_of_year, loan_type, property_type, loan_purpose, owner_occupancy, loan_amount_000s, rate_spread, hoepa_status, lien_status, respondent_id, loan_application_id, location_id
    )
    SELECT
        id,
        NULLIF(TRIM(as_of_year), '')::INTEGER,
        NULLIF(TRIM(loan_type), '')::SMALLINT,
        NULLIF(TRIM(property_type), '')::SMALLINT,
        NULLIF(TRIM(loan_purpose), '')::SMALLINT,
        NULLIF(TRIM(owner_occupancy), '')::SMALLINT,
        NULLIF(TRIM(loan_amount_000s), '')::INTEGER,
        NULLIF(TRIM(rate_spread), '')::NUMERIC(4,2),
        NULLIF(TRIM(hoepa_status), '')::SMALLINT,
        NULLIF(TRIM(lien_status), '')::SMALLINT,
        NULLIF(TRIM(respondent_id), ''),
        id,
        id
    FROM Preliminary;

    -- Applicant
    INSERT INTO Applicant (
        applicant_id, applicant_ethnicity, co_applicant_ethnicity, applicant_sex, co_applicant_sex, applicant_income_000s, loan_id
    )
    SELECT
        id,
        NULLIF(TRIM(applicant_ethnicity), '')::SMALLINT,
        NULLIF(TRIM(co_applicant_ethnicity), '')::SMALLINT,
        NULLIF(TRIM(applicant_sex), '')::SMALLINT,
        NULLIF(TRIM(co_applicant_sex), '')::SMALLINT,
        NULLIF(TRIM(applicant_income_000s), '')::INTEGER,
        id
    FROM Preliminary;

COMMIT;

-- now to load the applicant/coapplicant races 1-3 (4-5 are completely null so i didnt include it)

BEGIN;

    -- Applicant Races
    INSERT INTO ApplicantRace_A (applicant_id, rank, race_code)
    SELECT id, 1, NULLIF(TRIM(applicant_race_1), '')::SMALLINT
    FROM Preliminary WHERE NULLIF(TRIM(applicant_race_1), '') IS NOT NULL;

    INSERT INTO ApplicantRace_A (applicant_id, rank, race_code)
    SELECT id, 2, NULLIF(TRIM(applicant_race_2), '')::SMALLINT
    FROM Preliminary WHERE NULLIF(TRIM(applicant_race_2), '') IS NOT NULL;

    INSERT INTO ApplicantRace_A (applicant_id, rank, race_code)
    SELECT id, 3, NULLIF(TRIM(applicant_race_3), '')::SMALLINT
    FROM Preliminary WHERE NULLIF(TRIM(applicant_race_3), '') IS NOT NULL;

    -- Coapplicant Races
    INSERT INTO ApplicantRace_C (applicant_id, rank, race_code)
    SELECT id, 1, NULLIF(TRIM(co_applicant_race_1), '')::SMALLINT
    FROM Preliminary WHERE NULLIF(TRIM(co_applicant_race_1), '') IS NOT NULL;

    INSERT INTO ApplicantRace_C (applicant_id, rank, race_code)
    SELECT id, 2, NULLIF(TRIM(co_applicant_race_2), '')::SMALLINT
    FROM Preliminary WHERE NULLIF(TRIM(co_applicant_race_2), '') IS NOT NULL;

    INSERT INTO ApplicantRace_C (applicant_id, rank, race_code)
    SELECT id, 3, NULLIF(TRIM(co_applicant_race_3), '')::SMALLINT
    FROM Preliminary WHERE NULLIF(TRIM(co_applicant_race_3), '') IS NOT NULL;

COMMIT;

-- the null stuff

BEGIN;

    --NullAttributes
    INSERT INTO NullAttributes (
        null_values_id, loan_application_id, applicant_race_name_4, applicant_race_4, applicant_race_name_5, applicant_race_5, co_applicant_race_name_4, co_applicant_race_4,
        co_applicant_race_name_5, co_applicant_race_5, denial_reason_name_1, denial_reason_1, denial_reason_name_2, denial_reason_2, denial_reason_name_3, denial_reason_3,
        edit_status_name, edit_status, sequence_number, application_date_indicator
    )
    SELECT
        id,
        id,
        NULLIF(TRIM(applicant_race_name_4), ''),
        NULLIF(TRIM(applicant_race_4), '')::SMALLINT,
        NULLIF(TRIM(applicant_race_name_5), ''),
        NULLIF(TRIM(applicant_race_5), '')::SMALLINT,
        NULLIF(TRIM(co_applicant_race_name_4), ''),
        NULLIF(TRIM(co_applicant_race_4), '')::SMALLINT,
        NULLIF(TRIM(co_applicant_race_name_5), ''),
        NULLIF(TRIM(co_applicant_race_5), '')::SMALLINT,
        NULLIF(TRIM(denial_reason_name_1), ''),
        NULLIF(TRIM(denial_reason_1), '')::SMALLINT,
        NULLIF(TRIM(denial_reason_name_2), ''),
        NULLIF(TRIM(denial_reason_2), '')::SMALLINT,
        NULLIF(TRIM(denial_reason_name_3), ''),
        NULLIF(TRIM(denial_reason_3), '')::SMALLINT,
        NULLIF(TRIM(edit_status_name), ''),
        NULLIF(TRIM(edit_status), '')::SMALLINT,
        NULLIF(TRIM(sequence_number), '')::INTEGER,
        NULLIF(TRIM(application_date_indicator), '')
    FROM Preliminary;

COMMIT;

-- === constraint stuff ===
-- all of these are based on the data on the csv

-- codes
-- {1-8}
ALTER TABLE application DROP CONSTRAINT IF EXISTS check_application_action_taken;
ALTER TABLE application
    ADD CONSTRAINT check_application_action_taken
    CHECK (action_taken IN (1,2,3,4,5,6,7,8));

-- {1,2,3,5,7,9}
ALTER TABLE respondent DROP CONSTRAINT IF EXISTS check_agency_code;
ALTER TABLE respondent
     ADD CONSTRAINT check_agency_code
    CHECK (agency_code IN (1,2,3,5,7,9));

-- {1-5}
ALTER TABLE applicant DROP CONSTRAINT IF EXISTS check_applicant_sex;
ALTER TABLE applicant
    ADD CONSTRAINT check_applicant_sex
    CHECK (applicant_sex IN (1,2,3,4,5));

-- {1-5}
ALTER TABLE applicant DROP CONSTRAINT IF EXISTS check_co_applicant_sex;
ALTER TABLE applicant
    ADD CONSTRAINT check_co_applicant_sex
    CHECK (co_applicant_sex IN (1,2,3,4,5));

-- {1-4}
ALTER TABLE loan DROP CONSTRAINT IF EXISTS check_loan_type;
ALTER TABLE loan
    ADD CONSTRAINT check_loan_type
    CHECK (loan_type IN (1,2,3,4));

-- {1-3}
ALTER TABLE loan DROP CONSTRAINT IF EXISTS check_property_type;
ALTER TABLE loan
    ADD CONSTRAINT check_property_type
    CHECK (property_type IN (1,2,3));

-- {1-3}
ALTER TABLE loan DROP CONSTRAINT IF EXISTS check_loan_purpose;
ALTER TABLE loan
    ADD CONSTRAINT check_loan_purpose
    CHECK (loan_purpose IN (1,2,3));

-- {1-3}
ALTER TABLE loan DROP CONSTRAINT IF EXISTS check_owner_occupancy;
ALTER TABLE loan
    ADD CONSTRAINT check_owner_occupancy
    CHECK (owner_occupancy IN (1,2,3));

-- {1-2}
ALTER TABLE loan DROP CONSTRAINT IF EXISTS check_hoepa_status;
ALTER TABLE loan
    ADD CONSTRAINT check_hoepa_status
    CHECK (hoepa_status IN (1,2));

-- {1-4}
ALTER TABLE loan DROP CONSTRAINT IF EXISTS check_lien_status;
ALTER TABLE loan
    ADD CONSTRAINT check_lien_status
    CHECK (lien_status IN (1,2,3,4));

-- {1-3}
ALTER TABLE application DROP CONSTRAINT IF EXISTS check_application_preapproval;
ALTER TABLE application
    ADD CONSTRAINT check_application_preapproval
    CHECK (preapproval IN (1,2,3));

-- {0-9}
ALTER TABLE application DROP CONSTRAINT IF EXISTS check_application_purchaser_type;
ALTER TABLE application
    ADD CONSTRAINT check_application_purchaser_type
    CHECK (purchaser_type IN (0,1,2,3,4,5,6,7,8,9));

-- null checks for mapping
ALTER TABLE agency                      ALTER COLUMN agency_name SET NOT NULL;
ALTER TABLE agency                      ALTER COLUMN agency_abbr SET NOT NULL;
ALTER TABLE loantype                    ALTER COLUMN loan_type_name SET NOT NULL;
ALTER TABLE propertytype                ALTER COLUMN property_type_name SET NOT NULL;
ALTER TABLE loanpurpose                 ALTER COLUMN loan_purpose_name SET NOT NULL;
ALTER TABLE hoepastatus                 ALTER COLUMN hoepa_status_name SET NOT NULL;
ALTER TABLE lienstatus                  ALTER COLUMN lien_status_name SET NOT NULL;
ALTER TABLE actiontaken                 ALTER COLUMN action_taken_name SET NOT NULL;
ALTER TABLE preapproval                 ALTER COLUMN preapproval_name SET NOT NULL;
ALTER TABLE purchasertype               ALTER COLUMN purchaser_type_name SET NOT NULL;
ALTER TABLE ethnicity                   ALTER COLUMN applicant_ethnicity_name SET NOT NULL;
ALTER TABLE coethnicity                 ALTER COLUMN co_applicant_ethnicity_name SET NOT NULL;
ALTER TABLE sex                         ALTER COLUMN applicant_sex_name SET NOT NULL;
ALTER TABLE cosex                       ALTER COLUMN co_applicant_sex_name SET NOT NULL;
ALTER TABLE race                        ALTER COLUMN race_name SET NOT NULL;
ALTER TABLE state                       ALTER COLUMN state_abbr SET NOT NULL;
ALTER TABLE state                       ALTER COLUMN state_name SET NOT NULL;
ALTER TABLE county                      ALTER COLUMN county_name SET NOT NULL;
ALTER TABLE owneroccupancy              ALTER COLUMN owner_occupancy_name SET NOT NULL;

-- these will probably not be null mostly sanity checks
ALTER TABLE respondent
  ALTER COLUMN agency_code SET NOT NULL;

ALTER TABLE application
  ALTER COLUMN purchaser_type SET NOT NULL,
  ALTER COLUMN preapproval    SET NOT NULL,
  ALTER COLUMN action_taken   SET NOT NULL;

ALTER TABLE applicant
  ALTER COLUMN loan_id SET NOT NULL;
