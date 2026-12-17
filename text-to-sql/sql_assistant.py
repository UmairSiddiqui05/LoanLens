import sqlite3
import re
from textwrap import dedent
from llama_cpp import Llama

MODEL_PATH = "Phi-3-mini-4k-instruct-q4.gguf"
DB_PATH = "mortgage_small.db"
MAX_TOKENS = 200
CONTEXT_WINDOW = 2048

UNANSWERABLE_SENTINEL = "CANNOT_ANSWER_WITH_DB"
UNANSWERABLE_MESSAGE = "Question cannot be answered with this database."


def load_schema_from_db(conn: sqlite3.Connection) -> dict:
    """
    Introspect the SQLite database to get tables and columns.
    Returns: {table_name: [col1, col2, ...]}
    """
    schema = {}
    cursor = conn.cursor()
    cursor.execute("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%';")
    tables = [row[0] for row in cursor.fetchall()]

    for table in tables:
        cursor.execute(f"PRAGMA table_info({table});")
        cols = [row[1] for row in cursor.fetchall()]
        schema[table] = cols

    return schema


def format_schema_prompt(schema: dict) -> str:
    """
    Turn the schema dict into a compact text description for the LLM.
    """
    lines = []
    for table, cols in sorted(schema.items()):
        col_list = ", ".join(cols)
        lines.append(f"TABLE {table}({col_list})")
    return "\n".join(lines)


def build_system_prompt(schema_text: str) -> str:
    """
    Build the strict system-style instructions for SQL generation.
    """
    prompt = f"""
    You are an expert SQLite query generator.
    You must answer questions ONLY using the following SQLite database:

    {schema_text}

    RULES (STRICT):
    - You may ONLY output ONE of the following:
      1) A single valid SQLite SELECT statement that can run on this schema.
      2) The exact text: {UNANSWERABLE_SENTINEL}
    - The SELECT statement:
      * Must be a single statement.
      * Must start with the keyword SELECT.
      * Must end with a semicolon (;).
      * Must use ONLY the tables and columns listed in the schema above.
      * Must not invent new tables or columns.
      * Must not reference information that is not stored in this database.
      * Must not include comments, markdown, or explanations.
    - Do NOT include any natural-language explanation in your output.
    - If the question cannot be answered using ONLY the database and schema
      provided, output exactly {UNANSWERABLE_SENTINEL} and nothing else.
    """
    return dedent(prompt).strip()


def extract_first_select_statement(text: str) -> str | None:
    """
    Given the raw LLM completion, extract the first SELECT ...; statement.
    Returns the SQL string or None if no SELECT is found.
    """
    # If the model explicitly outputs the sentinel, handle that at a higher level.
    if UNANSWERABLE_SENTINEL in text:
        return UNANSWERABLE_SENTINEL

    # Find first occurrence of "SELECT" (case-insensitive)
    match = re.search(r"\bSELECT\b", text, flags=re.IGNORECASE)
    if not match:
        return None

    start = match.start()

    # Look for the first semicolon *after* the SELECT
    semi = text.find(";", start)
    if semi == -1:
        candidate = text[start:].strip()
    else:
        candidate = text[start:semi + 1].strip()

    # Basic sanity check: must start with SELECT
    if not candidate.upper().startswith("SELECT"):
        return None

    return candidate


def generate_sql(llm: Llama, system_prompt: str, question: str) -> str | None:
    """
    Use the LLM to generate a SQL query (or unanswerable sentinel) for the question.
    Returns:
      - SQL string (starting with SELECT) if answerable
      - UNANSWERABLE_SENTINEL if model says cannot answer
      - None if we could not get a usable SQL
    """
    prompt = f"""{system_prompt}

User question: {question}

SQL:
"""

    completion = llm(
        prompt,
        max_tokens=MAX_TOKENS,
        temperature=0.1,
        top_p=0.9,
        stop=None,
    )

    raw_text = completion["choices"][0]["text"].strip()

    # Extract the first SELECT statement or sentinel
    candidate = extract_first_select_statement(raw_text)

    if candidate is None:
        # No usable SQL, treat as unanswerable
        return None

    if candidate == UNANSWERABLE_SENTINEL:
        return UNANSWERABLE_SENTINEL

    return candidate


def execute_or_hard_fail(conn: sqlite3.Connection, sql: str) -> tuple[bool, list]:
    """
    Execute the SQL safely.
    - If execution succeeds, return (True, results).
    - If ANY sqlite3.Error occurs, treat as unanswerable: (False, []).
    """
    try:
        cur = conn.cursor()
        cur.execute(sql)
        rows = cur.fetchall()
        return True, rows
    except sqlite3.Error:
        # Hard-fail: DO NOT show SQL errors, just treat as unanswerable.
        return False, []


def main():
    # Connect to database and introspect schema
    conn = sqlite3.connect(DB_PATH)
    schema = load_schema_from_db(conn)
    schema_text = format_schema_prompt(schema)
    system_prompt = build_system_prompt(schema_text)

    print("Loading model... Please wait.")

    llm = Llama(
        model_path=MODEL_PATH,
        n_ctx=CONTEXT_WINDOW,
        n_threads=6,
        verbose=False,
    )

    print(f"\nConnected to database: {DB_PATH}\n")
    print("STRICT-MODE SQL Assistant ready.")
    print("Ask questions or type 'exit'.\n")

    try:
        while True:
            user_q = input("Enter your question: ").strip()
            if user_q.lower() in {"exit", "quit"}:
                break
            if not user_q:
                continue

            sql = generate_sql(llm, system_prompt, user_q)

            if sql is None or sql == UNANSWERABLE_SENTINEL:
                print(f"\n{UNANSWERABLE_MESSAGE}\n")
                print("-" * 50 + "\n")
                continue

            print(f"\nGenerated SQL (strict mode):\n{sql}\n")

            ok, rows = execute_or_hard_fail(conn, sql)

            if not ok:
                print(f"{UNANSWERABLE_MESSAGE}\n")
            else:
                if rows:
                    print("Query Result:")
                    for row in rows:
                        print(f"  {row}")
                else:
                    print("Query Result: (no rows)\n")

            print("\n" + "-" * 50 + "\n")

    finally:
        conn.close()
        print("Database connection closed.")


if __name__ == "__main__":
    main()
