from fastapi import FastAPI

app = FastAPI(title="hermes-runtime (mock)", version="0.2.0-wp0.2")


@app.get("/healthz")
def healthz():
    return {"status": "ok", "runtime": "hermes-mock", "wp": "0.2"}


@app.post("/v1/chat")
def chat():
    return {
        "tool_calls": [],
        "content": "mock response — WP6'da gerçek Hermes Agent runtime takılır",
    }
