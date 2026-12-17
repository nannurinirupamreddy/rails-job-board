"""Load-test GET /api/jobs with a fixed, seeded mix of searches.

    python3 script/loadtest.py --url http://127.0.0.1:3000 --requests 1000 --concurrency 8

The mix (same every run for a given --seed):
  40% keyword search (q=) on a role or skill word
  30% keyword + location + job_type filters
  20% filters only (location, job_type, remote)
  10% plain newest-first browsing on a random page 1-5
Prints p50/p95/p99 and fails if any request is not HTTP 200.
"""
import argparse
import json
import random
import statistics
import time
import urllib.parse
import urllib.request
from concurrent.futures import ThreadPoolExecutor

WORDS = ["engineer", "intern", "data", "python", "react", "rails", "analyst", "design", "sql", "kubernetes",
         "marketing", "research", "swift", "finance", "customers"]
CITIES = ["New York, NY", "San Francisco, CA", "Seattle, WA", "Austin, TX", "Boston, MA", "Chicago, IL"]
TYPES = ["internship", "full_time", "part_time"]


def queries(n, seed):
    rng = random.Random(seed)
    out = []
    for _ in range(n):
        r = rng.random()
        if r < 0.4:
            p = {"q": rng.choice(WORDS)}
        elif r < 0.7:
            p = {"q": rng.choice(WORDS), "location": rng.choice(CITIES), "job_type": rng.choice(TYPES)}
        elif r < 0.9:
            p = {"location": rng.choice(CITIES), "job_type": rng.choice(TYPES), "remote": rng.choice(["true", "false"])}
        else:
            p = {"page": rng.randint(1, 5)}
        out.append(urllib.parse.urlencode(p))
    return out


def hit(base, qs):
    t = time.perf_counter()
    with urllib.request.urlopen(f"{base}/api/jobs?{qs}", timeout=30) as r:
        body = r.read()
        status = r.status
    ms = (time.perf_counter() - t) * 1000
    json.loads(body)
    return status, ms


def pct(xs, p):
    xs = sorted(xs)
    return xs[min(len(xs) - 1, int(round(p / 100 * (len(xs) - 1))))]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--url", default="http://127.0.0.1:3000")
    ap.add_argument("--requests", type=int, default=1000)
    ap.add_argument("--concurrency", type=int, default=8)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--warmup", type=int, default=50)
    a = ap.parse_args()
    qs = queries(a.requests, a.seed)
    for q in queries(a.warmup, a.seed + 1000):
        hit(a.url, q)
    start = time.perf_counter()
    with ThreadPoolExecutor(a.concurrency) as ex:
        results = list(ex.map(lambda q: hit(a.url, q), qs))
    wall = time.perf_counter() - start
    bad = [s for s, _ in results if s != 200]
    ms = [m for _, m in results]
    print(json.dumps({
        "requests": len(ms), "concurrency": a.concurrency, "non_200": len(bad),
        "p50_ms": round(pct(ms, 50), 1), "p95_ms": round(pct(ms, 95), 1), "p99_ms": round(pct(ms, 99), 1),
        "mean_ms": round(statistics.mean(ms), 1), "req_per_s": round(len(ms) / wall, 1),
    }))
    raise SystemExit(1 if bad else 0)


if __name__ == "__main__":
    main()
