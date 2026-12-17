import os
import sys
import pandas as pd
import psycopg2

def main():

    if len(sys.argv) < 2:
        print("Error: You must provide a SQL SELECT query as an argument.")
        return

    query = sys.argv[1]

    try:
        # Connection settings come from the standard PG* environment variables
        conn = psycopg2.connect(
            host=os.environ.get("PGHOST", "localhost"),
            database=os.environ.get("PGDATABASE", "mortgage"),
            user=os.environ.get("PGUSER"),
        )

        # Run SQL and load into DataFrame
        df = pd.read_sql(query, conn)

        # Print result table
        if df.empty:
            print("(Query returned no rows)")
        else:
            print(df.to_string(index=False))

        conn.close()

    except Exception as e:
        print("QUERY ERROR:", str(e))


if __name__ == "__main__":
    main()
