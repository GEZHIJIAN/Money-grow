#!/usr/bin/env python3
"""Six-dimension opportunity scoring and ranking (Python 3 standard library only).

Input JSON schema (array or {"opportunities": [...]}):
[
  {
    "id": "opp-1",
    "title": "Senior Data Engineer, Remote (EU)",
    "scores": {"fit": 4, "income": 3, "cost": 5, "window": 4, "competition": 2, "risk": 5}
  }
]

Missing or null dimensions are ignored and weights are renormalized; output includes
"confidence": "partial" when any dimension is missing. A risk score of 0 hard-blocks
the item so high-risk opportunities cannot surface in the Top 5.

Optional --db persists results into the opportunities table defined in
references/database-schema.sql (initialize the database first with scripts/init_db.py).
"""

import argparse
import json
import sqlite3
import sys
from pathlib import Path

WEIGHTS = {
    "fit": 0.30,
    "income": 0.20,
    "cost": 0.15,
    "window": 0.10,
    "competition": 0.10,
    "risk": 0.15,
}
HIGH_RISK_SCORE = 0
DIMENSION_COLUMNS = {
    "fit": "score_fit",
    "income": "score_income",
    "cost": "score_cost",
    "window": "score_window",
    "competition": "score_competition",
    "risk": "score_risk",
}


def score_one(item: dict) -> dict:
    raw = item.get("scores") or {}
    known = {}
    for key, weight in WEIGHTS.items():
        value = raw.get(key)
        if value is None:
            continue
        try:
            num = float(value)
        except (TypeError, ValueError):
            continue
        if num < 0 or num > 5:
            raise ValueError(f"score out of range [0,5] for {key}: {num}")
        if key == "risk" and num <= HIGH_RISK_SCORE:
            return {
                "id": item.get("id", ""),
                "title": item.get("title", ""),
                "total": 0.0,
                "confidence": "full",
                "blocked": True,
                "reason": "risk score is 0: high risk, do not recommend",
            }
        known[key] = num

    if not known:
        raise ValueError("no valid dimension scores found")

    weight_sum = sum(WEIGHTS[k] for k in known)
    total = sum(WEIGHTS[k] * v / weight_sum for k, v in known.items()) * 20.0
    return {
        "id": item.get("id", ""),
        "title": item.get("title", ""),
        "total": round(total, 1),
        "confidence": "full" if len(known) == len(WEIGHTS) else "partial",
        "blocked": False,
        "dimensions_used": sorted(known),
        "scores": known,
    }


def persist_to_db(results: list, items_by_id: dict, db_path: Path) -> int:
    conn = sqlite3.connect(db_path)
    try:
        conn.execute("PRAGMA foreign_keys = ON")
        for row in results:
            item = items_by_id.get(row["id"], {})
            scores = row.get("scores", {})
            columns = ["id", "title", "total_score", "confidence", "blocked", "block_reason"]
            values = [
                row["id"], row["title"], row["total"], row["confidence"],
                1 if row["blocked"] else 0, row.get("reason", ""),
            ]
            for dim, col in DIMENSION_COLUMNS.items():
                columns.append(col)
                values.append(scores.get(dim))
            for extra in ("kind", "profile_id", "source_id", "ref_table", "ref_id", "rationale"):
                if extra in item:
                    columns.append(extra)
                    values.append(item[extra])
            placeholders = ", ".join("?" for _ in columns)
            sql = (
                f"INSERT INTO opportunities ({', '.join(columns)}) VALUES ({placeholders}) "
                "ON CONFLICT(id) DO UPDATE SET " + ", ".join(f"{c} = excluded.{c}" for c in columns if c != "id")
            )
            conn.execute(sql, values)
        conn.commit()
    finally:
        conn.close()
    return len(results)


def main() -> int:
    parser = argparse.ArgumentParser(description="Score and rank global income opportunities.")
    parser.add_argument("--input", required=True, help="Path to input JSON file")
    parser.add_argument("--out", help="Path to output JSON file (default: stdout)")
    parser.add_argument("--db", help="Optional SQLite DB path to persist scored opportunities")
    args = parser.parse_args()

    data = json.loads(Path(args.input).read_text(encoding="utf-8"))
    items = data["opportunities"] if isinstance(data, dict) else data
    if not isinstance(items, list):
        print("input must be a JSON array or an object with an 'opportunities' array", file=sys.stderr)
        return 2

    valid_items = [item for item in items if isinstance(item, dict)]
    results = [score_one(item) for item in valid_items]
    # Unblocked first, then descending score, then title for deterministic ordering.
    results.sort(key=lambda r: (r["blocked"], -r["total"], r["title"]))
    if args.db:
        persist_to_db(results, {item.get("id", ""): item for item in valid_items}, Path(args.db))

    payload = {
        "rubric": "money-grow six-dimension weighted score (0-100)",
        "count": len(results),
        "ranked": results,
        "note": "Initial screening only; always verify against original sources before reporting.",
    }
    text = json.dumps(payload, ensure_ascii=False, indent=2)
    if args.out:
        Path(args.out).write_text(text + "\n", encoding="utf-8")
        print(f"Wrote {len(results)} ranked opportunities to {args.out}")
    else:
        print(text)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
