import { describe, expect, it } from "vitest";
import { buildQuery, postedLabel, type Filters } from "./api";

const empty: Filters = { q: "", location: "", jobType: "", remoteOnly: false, page: 1 };

describe("buildQuery", () => {
  it("sends only per_page when no filters are set", () => {
    expect(buildQuery(empty)).toBe("per_page=20");
  });

  it("trims text and includes every set filter", () => {
    const q = buildQuery({ q: "  rails ", location: "Boston, MA", jobType: "internship", remoteOnly: true, page: 3 });
    expect(Object.fromEntries(new URLSearchParams(q))).toEqual({
      q: "rails", location: "Boston, MA", job_type: "internship", remote: "true", page: "3", per_page: "20",
    });
  });

  it("encodes special characters safely", () => {
    expect(buildQuery({ ...empty, q: "c++ & 100%" })).toContain("q=c%2B%2B+%26+100%25");
  });

  it("leaves out page 1 and whitespace-only text", () => {
    expect(buildQuery({ ...empty, q: "   ", location: " ", page: 1 })).toBe("per_page=20");
  });
});

describe("postedLabel", () => {
  const now = new Date("2026-12-16T12:00:00Z");
  it.each([
    ["2026-12-16T08:00:00Z", "today"],
    ["2026-12-15T11:00:00Z", "yesterday"],
    ["2026-12-06T12:00:00Z", "10 days ago"],
    ["2026-11-10T12:00:00Z", "1 month ago"],
    ["2026-08-01T12:00:00Z", "4 months ago"],
  ])("%s -> %s", (iso, label) => {
    expect(postedLabel(iso, now)).toBe(label);
  });
});
