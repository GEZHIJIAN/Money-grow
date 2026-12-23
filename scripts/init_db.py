#!/usr/bin/env python3
"""Initialize the Money Grow SQLite database and seed the global source registry.

Python 3 standard library only. Example:

    python3 scripts/init_db.py --db data/money_grow.db
"""

import argparse
import json
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE_FIELDS = (
    "id", "name", "category", "region", "url",
    "access_mode", "reliability_tier", "terms_note",
)


def init_database(db_path: Path, schema_path: Path, sources_path: Path) -> dict:
    schema = schema_path.read_text(encoding="utf-8")
    registry = json.loads(sources_path.read_text(encoding="utf-8"))
    sources = registry.get("sources", [])
    if not sources:
        raise ValueError("source registry is empty")

    db_path.parent.mkdir(parents=True, exist_ok=True)
    conn = sqlite3.connect(db_path)
    try:
        conn.execute("PRAGMA foreign_keys = ON")
        conn.executescript(schema)
        sql = """
            INSERT INTO data_sources ({fields})
            VALUES ({placeholders})
            ON CONFLICT(id) DO UPDATE SET
                name = excluded.name,
                category = excluded.category,
                region = excluded.region,
                url = excluded.url,
                access_mode = excluded.access_mode,
                reliability_tier = excluded.reliability_tier,
                terms_note = excluded.terms_note
        """.format(
            fields=", ".join(SOURCE_FIELDS),
            placeholders=", ".join("?" for _ in SOURCE_FIELDS),
        )
        for src in sources:
            conn.execute(sql, tuple(src.get(key, "") for key in SOURCE_FIELDS))
        conn.commit()

        by_category = dict(
            conn.execute(
                "SELECT category, COUNT(*) FROM data_sources WHERE enabled = 1 GROUP BY category"
            ).fetchall()
        )
        tables = [
            row[0] for row in conn.execute(
                "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' ORDER BY name"
            ).fetchall()
        ]
    finally:
        conn.close()

    return {"db": str(db_path), "sources_total": len(sources), "by_category": by_category, "tables": tables}


def main() -> int:
    parser = argparse.ArgumentParser(description="Initialize the Money Grow global opportunity database.")
    parser.add_argument("--db", default=str(ROOT / "data" / "money_grow.db"), help="SQLite database path")
    parser.add_argument("--schema", default=str(ROOT / "references" / "database-schema.sql"), help="SQL schema path")
    parser.add_argument("--sources", default=str(ROOT / "scripts" / "sources.json"), help="Source registry JSON path")
    args = parser.parse_args()

    stats = init_database(Path(args.db), Path(args.schema), Path(args.sources))
    print(json.dumps(stats, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
