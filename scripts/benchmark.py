"""Run against the isolated database created by scripts/benchmark.sh."""
import json
import statistics
import subprocess


QUERIES = {
    "customer_history": """
        SELECT rental_id, start, planned_end, status FROM rentals
        WHERE customer_id = (SELECT min(customer_id) FROM customers WHERE phone LIKE '+7 (000) 300-%')
        ORDER BY start DESC, rental_id DESC LIMIT 20
    """,
    "station_history": """
        SELECT rental_id, start, planned_end, status FROM rentals
        WHERE station_id = 1 AND start >= TIMESTAMPTZ '2024-02-01+03'
                             AND start < TIMESTAMPTZ '2024-02-04+03'
        ORDER BY start DESC, rental_id DESC LIMIT 20
    """,
    "daily_revenue": """
        SELECT rentals.station_id, sum(payments.cost) AS income
        FROM payments JOIN rentals USING (rental_id)
        WHERE payments.status = 'paid'
          AND paid_at >= TIMESTAMPTZ '2024-02-10+03' AND paid_at < TIMESTAMPTZ '2024-02-11+03'
        GROUP BY rentals.station_id ORDER BY rentals.station_id
    """,
}


def psql(*arguments):
    return subprocess.check_output(
        ["psql", "-X", "-v", "ON_ERROR_STOP=1", "-qAt", *arguments], text=True,
    )


def measure():
    results = {}
    for name, query in QUERIES.items():
        statement = "EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON) " + query
        psql("-c", statement)
        samples = [json.loads(psql("-c", statement))[0] for _ in range(5)]
        sample = samples[-1]
        results[name] = {
            "median_ms": statistics.median(run["Execution Time"] for run in samples),
            "shared_buffers": sample["Plan"]["Shared Hit Blocks"] + sample["Plan"]["Shared Read Blocks"],
            "plan": sample["Plan"],
            "result": psql("-c", query).splitlines(),
        }
    return results


def main():
    print(psql("-c", """
        SELECT 'rentals=' || count(*) FROM rentals
        UNION ALL SELECT 'payments=' || count(*) FROM payments
        UNION ALL SELECT 'inspections=' || count(*) FROM service_jobs
    """), end="")
    before = measure()
    psql("-f", "database/indexes.sql")
    after = measure()
    for name in QUERIES:
        if before[name]["result"] != after[name]["result"]:
            raise RuntimeError(f"Different query results for {name}")
        print(f"{name}: {before[name]['median_ms']} → {after[name]['median_ms']} ms; "
              f"buffers {before[name]['shared_buffers']} → {after[name]['shared_buffers']}")
    with open("benchmark-results.json", "w", encoding="utf-8") as file:
        json.dump({"before": before, "after": after}, file, ensure_ascii=False, indent=2)


if __name__ == "__main__":
    main()
