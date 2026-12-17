from llama_cpp import Llama

# load model
llm = Llama(model_path="phi-4-mini-instruct-F16.gguf", n_ctx=4096)

# load schema
with open("schema_small.sql", "r") as f:
    schema = f.read()

while True:
    question = input("Ask a question (or type exit): ")

    if question.lower() == "exit":
        break

    prompt = f"""
You are an expert SQL assistant.
Given the database schema:

{schema}

Write ONLY a PostgreSQL SELECT query.
No explanation. No markdown. No backticks.

Question: {question}
SQL:
"""

    result = llm(prompt, max_tokens=300)
    sql = result["choices"][0]["text"].strip()

    print("\n--- GENERATED SQL ---")
    print(sql)
    print("---------------------\n")
