// Typed client for the Rails API. The base URL comes from VITE_API_URL
// (default http://localhost:3000) so the UI can point at any deployment.

export type JobType = "internship" | "full_time" | "part_time";

export interface JobCard {
  id: number;
  title: string;
  employer: string;
  location: string;
  job_type: JobType;
  remote: boolean;
  posted_at: string;
}

export interface SearchResult {
  jobs: JobCard[];
  page: number;
  per_page: number;
  total: number;
  total_pages: number;
}

export interface Filters {
  q: string;
  location: string;
  jobType: JobType | "";
  remoteOnly: boolean;
  page: number;
}

export const API_URL: string = import.meta.env.VITE_API_URL ?? "http://localhost:3000";

/** Query string for GET /api/jobs. Empty filters are left out so the URL stays clean. */
export function buildQuery(f: Filters, perPage = 20): string {
  const p = new URLSearchParams();
  if (f.q.trim()) p.set("q", f.q.trim());
  if (f.location.trim()) p.set("location", f.location.trim());
  if (f.jobType) p.set("job_type", f.jobType);
  if (f.remoteOnly) p.set("remote", "true");
  if (f.page > 1) p.set("page", String(f.page));
  p.set("per_page", String(perPage));
  return p.toString();
}

export const JOB_TYPE_LABELS: Record<JobType, string> = {
  internship: "Internship",
  full_time: "Full-time",
  part_time: "Part-time",
};

/** "3 days ago" style label; `now` is injectable for tests. */
export function postedLabel(iso: string, now: Date = new Date()): string {
  const days = Math.floor((now.getTime() - new Date(iso).getTime()) / 86_400_000);
  if (days <= 0) return "today";
  if (days === 1) return "yesterday";
  if (days < 30) return `${days} days ago`;
  const months = Math.floor(days / 30);
  return months === 1 ? "1 month ago" : `${months} months ago`;
}

async function request<T>(path: string, init: RequestInit = {}, token?: string): Promise<T> {
  const headers = new Headers(init.headers);
  if (token) headers.set("Authorization", `Bearer ${token}`);
  const res = await fetch(`${API_URL}${path}`, { ...init, headers });
  if (!res.ok) {
    const body = await res.json().catch(() => ({}));
    throw new Error(body.error ?? `request failed (${res.status})`);
  }
  return (res.status === 204 ? undefined : await res.json()) as T;
}

export const api = {
  search: (f: Filters) => request<SearchResult>(`/api/jobs?${buildQuery(f)}`),
  save: (id: number, token: string) => request(`/api/jobs/${id}/save`, { method: "POST" }, token),
  unsave: (id: number, token: string) => request(`/api/jobs/${id}/save`, { method: "DELETE" }, token),
  saved: (token: string) => request<SearchResult>(`/api/saved_jobs?per_page=50`, {}, token),
};
