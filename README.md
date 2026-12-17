# LoanLens: NJ Mortgage Database + Natural-Language SQL Assistant

Two connected pieces built on public **HMDA (Home Mortgage Disclosure Act)** loan application data for New Jersey:

1. **Database design.** Takes the flat HMDA file, normalizes it into a **3NF PostgreSQL schema** of 24 tables, and proves the decomposition is lossless.
2. **Text-to-SQL assistant.** Lets you ask a database questions in plain English. A **local LLM (Phi-3 Mini, running offline through `llama.cpp`)** turns each question into SQL, and the assistant runs it and returns the results.

## 1. Database design (`database-design/`)

| Script | What it does |
|---|---|
| `01_preliminary_load.sql` | Stages the raw HMDA CSV into a single wide `Preliminary` table |
| `02_create_normalized_db.sql` | Builds the normalized schema: 18 lookup tables (agency, loan type, property type, purpose, action taken, denial reason, race, ethnicity, sex, state, county, MSA…), plus `Location`, `Applicant`, `Co_Applicant`, `Applicant_Race`, `Co_Applicant_Race` and the central `Loan_Application` fact table, all with primary and foreign keys |
| `03_lossless_decomposition_check.sql` | Rebuilds the original flat table (`Reconstructed`) by joining every normalized table back together, showing no rows are lost |
| `04_export_csv.sql` | Exports the reconstructed table to CSV |
| `normalized_relations.pdf` | Functional dependencies and the normalization rationale |

Design challenges solved:
- HMDA stores up to five race codes per applicant in separate columns. These were unpivoted into `Applicant_Race (applicant_id, rank, race_code)` with `UNION ALL`.
- Blank and NULL codes made strict joins drop rows, so `LEFT JOIN`s were used to keep every application.
- Every `Loan_Application` foreign key is guaranteed to resolve to a lookup or location row.

Questions the schema answers easily include approval and denial rates by county, lender volume by county or MSA, average loan amount by income band, and how denial rates vary across applicant demographics.

## 2. Natural-language SQL assistant (`text-to-sql/`)

```
"What is the average loan amount for owner-occupied homes?"
        │
        ▼  schema read from the database itself + strict prompt
   Phi-3 Mini (local, quantized GGUF via llama-cpp-python)
        │
        ▼  first SELECT …; pulled from the output
   SQLite executes it ──► results
        │
        └── anything unanswerable, invalid or failing ──► "Question cannot be answered with this database."
```

`sql_assistant.py` is built to never return made-up answers:
- It reads the schema straight from the database, so the prompt always matches the real tables and columns.
- The prompt only allows a single `SELECT` statement or an exact "cannot answer" sentinel.
- It extracts only the first `SELECT …;` from the model's output, and runs it with low temperature (0.1).
- If the generated SQL fails to run, it answers "cannot be answered" instead of showing errors or guesses.

| File | Purpose |
|---|---|
| `sql_assistant.py` | Interactive strict-mode assistant over SQLite |
| `mortgage_small.db` / `schema_small.sql` | Small sample database (Loan, Applicant, ApplicantRace_A, Race) for demos |
| `normalized_tables.sql` | Full normalized schema used for prompting |
| `simple_sql_prompt.py` | Minimal version that only generates PostgreSQL queries |
| `run_postgres_query.py` | Runs a generated query against the full PostgreSQL database (reads `PGHOST`, `PGDATABASE`, `PGUSER`) |

### Run it

```bash
pip install llama-cpp-python pandas psycopg2-binary
# Download a quantized Phi-3 model, e.g. Phi-3-mini-4k-instruct-q4.gguf (~2.3 GB),
# into text-to-sql/ (not included in this repo because of its size)
cd text-to-sql
python sql_assistant.py
```

## Team

Group projects with Akshar Vedantham, Ujjaval Patel and Varalika Varanasi (database design), and Andy Yang, Yash Singh and Ammar Majeed (SQL assistant). My parts: the reconstruction/lossless-decomposition script and CSV export and testing, then the LLM integration and SQL cleaning for the assistant.

## Tech

PostgreSQL · SQLite · SQL (3NF design, `UNION ALL` unpivots, lossless joins) · Python · llama.cpp / llama-cpp-python · Phi-3 Mini · pandas · psycopg2
