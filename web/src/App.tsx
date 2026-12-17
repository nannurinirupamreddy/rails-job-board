import { useEffect, useState, type FormEvent } from "react";
import { api, JOB_TYPE_LABELS, postedLabel, type Filters, type JobType, type SearchResult } from "./api";

const START: Filters = { q: "", location: "", jobType: "", remoteOnly: false, page: 1 };

export default function App() {
  const [draft, setDraft] = useState<Filters>(START);
  const [filters, setFilters] = useState<Filters>(START);
  const [result, setResult] = useState<SearchResult | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);
  const [token, setToken] = useState(() => localStorage.getItem("jobboard.token") ?? "");
  const [saved, setSaved] = useState<Set<number>>(new Set());

  useEffect(() => {
    let cancelled = false;
    setLoading(true);
    setError(null);
    api.search(filters)
      .then((r) => !cancelled && setResult(r))
      .catch((e: Error) => !cancelled && setError(e.message))
      .finally(() => !cancelled && setLoading(false));
    return () => { cancelled = true; };
  }, [filters]);

  useEffect(() => {
    localStorage.setItem("jobboard.token", token);
    if (!token) { setSaved(new Set()); return; }
    api.saved(token)
      .then((r) => setSaved(new Set(r.jobs.map((j) => j.id))))
      .catch(() => setSaved(new Set()));
  }, [token]);

  function submit(e: FormEvent) {
    e.preventDefault();
    setFilters({ ...draft, page: 1 });
  }

  async function toggleSave(id: number) {
    if (!token) { setError("Paste your student API token to save jobs."); return; }
    const wasSaved = saved.has(id);
    const next = new Set(saved);
    if (wasSaved) next.delete(id); else next.add(id);
    setSaved(next); // optimistic; rolled back below if the request fails
    try {
      await (wasSaved ? api.unsave(id, token) : api.save(id, token));
    } catch (e) {
      setSaved(saved);
      setError((e as Error).message);
    }
  }

  const goTo = (page: number) => setFilters({ ...filters, page });

  return (
    <main>
      <h1>Job Board</h1>
      <form onSubmit={submit} className="filters" aria-label="Search jobs">
        <input aria-label="Keyword" placeholder="Title, skill, or keyword" value={draft.q}
               onChange={(e) => setDraft({ ...draft, q: e.target.value })} />
        <input aria-label="Location" placeholder="City, ST" value={draft.location}
               onChange={(e) => setDraft({ ...draft, location: e.target.value })} />
        <select aria-label="Job type" value={draft.jobType}
                onChange={(e) => setDraft({ ...draft, jobType: e.target.value as JobType | "" })}>
          <option value="">Any type</option>
          {Object.entries(JOB_TYPE_LABELS).map(([v, label]) => <option key={v} value={v}>{label}</option>)}
        </select>
        <label><input type="checkbox" checked={draft.remoteOnly}
                      onChange={(e) => setDraft({ ...draft, remoteOnly: e.target.checked })} /> Remote only</label>
        <button type="submit">Search</button>
      </form>

      <label className="token">Student API token{" "}
        <input aria-label="Student API token" value={token} onChange={(e) => setToken(e.target.value.trim())} />
      </label>

      {error && <p role="alert" className="error">{error}</p>}
      {loading && <p aria-live="polite">Searching…</p>}

      {result && !loading && (
        <>
          <p aria-live="polite">{result.total.toLocaleString()} jobs</p>
          <ul className="jobs">
            {result.jobs.map((j) => (
              <li key={j.id}>
                <div>
                  <strong>{j.title}</strong> · {j.employer}
                  <div className="meta">
                    {j.location}{j.remote ? " · Remote" : ""} · {JOB_TYPE_LABELS[j.job_type]} · {postedLabel(j.posted_at)}
                  </div>
                </div>
                <button onClick={() => toggleSave(j.id)} aria-pressed={saved.has(j.id)}>
                  {saved.has(j.id) ? "Saved" : "Save"}
                </button>
              </li>
            ))}
          </ul>
          <nav aria-label="Pages" className="pager">
            <button disabled={result.page <= 1} onClick={() => goTo(result.page - 1)}>Previous</button>
            <span>Page {result.page} of {Math.max(result.total_pages, 1)}</span>
            <button disabled={result.page >= result.total_pages} onClick={() => goTo(result.page + 1)}>Next</button>
          </nav>
        </>
      )}
    </main>
  );
}
