import type { Branch } from "../types/branch";

const API_BASE = "http://localhost:80/api/v1";

export async function fetchBranches(): Promise<Branch[]> {
  const response = await fetch(`${API_BASE}/branches`, {
    next: { revalidate: 30 },
    headers: {
      // TODO: forward Authorization from cookie/session
      Authorization: ""
    }
  });
  if (!response.ok) return [];
  const json = (await response.json()) as { branches?: Branch[] };
  return json.branches ?? [];
}

export async function fetchBranch(id: string): Promise<Branch | null> {
  const response = await fetch(`${API_BASE}/branches/${id}`, {
    cache: "no-store",
    headers: {
      // TODO: forward Authorization from cookie/session
      Authorization: ""
    }
  });
  if (!response.ok) return null;
  const json = (await response.json()) as { branch?: Branch };
  return json.branch ?? null;
}
