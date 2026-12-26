from fastapi import FastAPI
import duckdb
from pydantic import BaseModel
from fastapi.middleware.cors import CORSMiddleware
from queries import PHASE_SUMMARY_QUERY

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/phases/summary")
def phase_summary():
    result = duckdb.sql(PHASE_SUMMARY_QUERY)
    rows = result.fetchall()
    return [dict(zip(result.columns,row)) for row in rows]