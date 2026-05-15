import type { Branch } from "../types/branch";

const API_BASE =
  process.env.API_BASE_URL ??
  process.env.NEXT_PUBLIC_API_BASE_URL ??
  "http://localhost:80/api/v1";

async function apiFetch(
  path: string,
  init?: RequestInit
): Promise<Response | null> {
  try {
    return await fetch(`${API_BASE}${path}`, init);
  } catch {
    return null;
  }
}

export async function fetchBranches(): Promise<Branch[]> {
  const response = await apiFetch("/branches", {
    cache: "no-store",
    headers: {
      // TODO: forward Authorization from cookie/session
      Authorization: ""
    }
  });
  if (!response?.ok) return [];
  const json = (await response.json()) as { branches?: Branch[] };
  return json.branches ?? [];
}

export async function fetchBranch(id: string): Promise<Branch | null> {
  const response = await apiFetch(`/branches/${id}`, {
    cache: "no-store",
    headers: {
      // TODO: forward Authorization from cookie/session
      Authorization: ""
    }
  });
  if (!response?.ok) return null;
  const json = (await response.json()) as { branch?: Branch };
  return json.branch ?? null;
}
