-- ==== SCHEMA FOR LLM (schema_small.sql) ====

CREATE TABLE Loan (
    loan_id INTEGER PRIMARY KEY,
    loan_type SMALLINT,
    property_type SMALLINT,
    loan_purpose SMALLINT,
    owner_occupancy SMALLINT,
    loan_amount_000s INTEGER,
    respondent_id VARCHAR(100)
);

CREATE TABLE Applicant (
    applicant_id INTEGER PRIMARY KEY,
    applicant_income_000s INTEGER,
    applicant_ethnicity SMALLINT,
    applicant_sex SMALLINT,
    loan_id INTEGER REFERENCES Loan(loan_id)
);

CREATE TABLE ApplicantRace_A (
    applicant_id INTEGER REFERENCES Applicant(applicant_id),
    rank SMALLINT,
    race_code SMALLINT,
    PRIMARY KEY(applicant_id, rank)
);

CREATE TABLE Race (
    race_code SMALLINT PRIMARY KEY,
    race_name VARCHAR(100)
);

INSERT INTO Loan VALUES
(1, 1, 1, 1, 1, 250, 'RESP001'),
(2, 3, 1, 1, 2, 180, 'RESP002'),
(3, 2, 2, 3, 1, 400, 'RESP003');

INSERT INTO Applicant VALUES
(101, 85, 1, 1, 1),
(102, 110, 2, 1, 2),
(103, 60, 1, 2, 3);

INSERT INTO Race VALUES
(1, 'White'),
(2, 'Black or African American'),
(3, 'Asian');

INSERT INTO ApplicantRace_A VALUES
(101, 1, 1),
(102, 1, 2),
(103, 1, 3);
