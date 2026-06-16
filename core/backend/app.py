from fastapi import FastAPI

app = FastAPI(title="erp-nl-agent backend", version="0.2.0-wp0.2")


@app.get("/healthz")
def healthz():
    return {"status": "ok", "service": "backend", "wp": "0.2"}


@app.get("/")
def root():
    return {"service": "erp-nl-agent backend", "status": "placeholder — wired in WP5"}
