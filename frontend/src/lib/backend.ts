import type { ApiResult } from "./types";

function backendBase(): string {
  const base = process.env.BACKEND_API_BASE_URL?.replace(/\/$/, "");
  if (!base) {
    throw new Error("BACKEND_API_BASE_URL is not configured");
  }
  return base;
}

export async function fetchBackend<T>(path: string): Promise<ApiResult<T>> {
  const url = `${backendBase()}${path.startsWith("/") ? path : `/${path}`}`;

  try {
    const res = await fetch(url, {
      method: "GET",
      cache: "no-store",
      headers: { Accept: "application/json" },
    });

    if (!res.ok) {
      const text = await res.text().catch(() => "");
      return {
        ok: false,
        status: res.status,
        error: text || `Backend returned HTTP ${res.status}`,
      };
    }

    const data = (await res.json()) as T;
    return { ok: true, data };
  } catch (err) {
    return {
      ok: false,
      error: err instanceof Error ? err.message : "Unknown fetch error",
    };
  }
}
