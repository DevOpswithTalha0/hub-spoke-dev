import { NextResponse } from "next/server";
import { fetchBackend } from "@/lib/backend";
import type { DatabaseResponse } from "@/lib/types";

export const dynamic = "force-dynamic";

export async function GET() {
  const result = await fetchBackend<DatabaseResponse>("/database");
  if (!result.ok) {
    return NextResponse.json(
      { ok: false, error: result.error, status: result.status ?? 502 },
      { status: 502 }
    );
  }
  return NextResponse.json({ ok: true, data: result.data });
}
