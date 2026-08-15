"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import { StatusCard, type PanelState } from "./StatusCard";

async function load(path: string): Promise<PanelState> {
  try {
    const res = await fetch(path, { cache: "no-store" });
    const json = await res.json();
    if (!res.ok || json.ok === false) {
      return {
        status: "error",
        message: json.error || `Request failed (${res.status})`,
      };
    }
    return { status: "ok", body: json.data ?? json };
  } catch (err) {
    return {
      status: "error",
      message: err instanceof Error ? err.message : "Request failed",
    };
  }
}

export function Dashboard() {
  const [health, setHealth] = useState<PanelState>({ status: "idle" });
  const [database, setDatabase] = useState<PanelState>({ status: "idle" });
  const [appinfo, setAppinfo] = useState<PanelState>({ status: "idle" });
  const [time, setTime] = useState<PanelState>({ status: "idle" });
  const [lastSynced, setLastSynced] = useState<string>("—");

  const refreshHealth = useCallback(async () => {
    setHealth({ status: "loading" });
    setHealth(await load("/api/health"));
  }, []);

  const refreshDatabase = useCallback(async () => {
    setDatabase({ status: "loading" });
    setDatabase(await load("/api/database"));
  }, []);

  const refreshAppinfo = useCallback(async () => {
    setAppinfo({ status: "loading" });
    setAppinfo(await load("/api/appinfo"));
  }, []);

  const refreshTime = useCallback(async () => {
    setTime({ status: "loading" });
    setTime(await load("/api/time"));
  }, []);

  const refreshAll = useCallback(async () => {
    await Promise.all([
      refreshHealth(),
      refreshDatabase(),
      refreshAppinfo(),
      refreshTime(),
    ]);
    setLastSynced(new Date().toLocaleTimeString());
  }, [refreshHealth, refreshDatabase, refreshAppinfo, refreshTime]);

  useEffect(() => {
    void refreshAll();
  }, [refreshAll]);

  const healthyCount = useMemo(() => {
    return [health, database, appinfo, time].filter((s) => s.status === "ok")
      .length;
  }, [health, database, appinfo, time]);

  return (
    <div className="mx-auto w-[min(1120px,calc(100%-1.25rem))] pb-10 pt-6 sm:pt-10">
      <header className="mb-8 animate-rise sm:mb-10">
        <div className="flex flex-col gap-6 lg:flex-row lg:items-end lg:justify-between">
          <div className="max-w-2xl">
            <p className="mb-2 text-xs font-semibold uppercase tracking-[0.22em] text-sand-400">
              HubSpoke
            </p>
            <h1 className="text-balance text-3xl font-bold tracking-tight text-ink-50 sm:text-4xl md:text-5xl">
              Control plane
            </h1>
            <p className="mt-3 max-w-xl text-sm leading-relaxed text-ink-300 sm:text-base">
              Production-style Next.js dashboard for your Azure Hub-and-Spoke
              stack — Web App, private Function APIs, and Azure SQL health in
              one place.
            </p>
          </div>

          <div className="flex flex-wrap items-center gap-3">
            <div className="rounded-2xl border border-white/10 bg-ink-900/50 px-4 py-3">
              <p className="text-[11px] uppercase tracking-wide text-ink-400">
                Checks healthy
              </p>
              <p className="text-2xl font-semibold text-moss-300">
                {healthyCount}
                <span className="text-base text-ink-400"> / 4</span>
              </p>
            </div>
            <div className="rounded-2xl border border-white/10 bg-ink-900/50 px-4 py-3">
              <p className="text-[11px] uppercase tracking-wide text-ink-400">
                Last sync
              </p>
              <p className="font-mono text-sm text-ink-100">{lastSynced}</p>
            </div>
            <button
              type="button"
              onClick={() => void refreshAll()}
              className="rounded-full bg-moss-500 px-5 py-3 text-sm font-semibold text-ink-950 transition hover:-translate-y-0.5 hover:bg-moss-400"
            >
              Refresh all
            </button>
          </div>
        </div>
      </header>

      <div className="mb-6 overflow-hidden rounded-2xl border border-white/10 bg-ink-900/40 p-4 sm:p-5">
        <p className="mb-3 text-xs font-semibold uppercase tracking-[0.16em] text-ink-400">
          Request path
        </p>
        <ol className="grid gap-2 text-sm text-ink-200 sm:grid-cols-2 lg:grid-cols-4">
          <li className="rounded-xl border border-white/5 bg-black/20 px-3 py-2">
            1. Browser → Next.js
          </li>
          <li className="rounded-xl border border-white/5 bg-black/20 px-3 py-2">
            2. Server → Function API
          </li>
          <li className="rounded-xl border border-white/5 bg-black/20 px-3 py-2">
            3. Private DNS → PE
          </li>
          <li className="rounded-xl border border-white/5 bg-black/20 px-3 py-2">
            4. Function → Azure SQL
          </li>
        </ol>
      </div>

      <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
        <StatusCard
          title="Backend status"
          subtitle="Function /api/health"
          state={health}
          onRefresh={() => void refreshHealth()}
        />
        <StatusCard
          title="Database status"
          subtitle="Function /api/database → Azure SQL"
          state={database}
          onRefresh={() => void refreshDatabase()}
          delayClass="[animation-delay:80ms]"
        />
        <StatusCard
          title="Application info"
          subtitle="Function /api/appinfo"
          state={appinfo}
          onRefresh={() => void refreshAppinfo()}
          delayClass="[animation-delay:140ms]"
        />
        <StatusCard
          title="Server time"
          subtitle="Function /api/time (UTC)"
          state={time}
          onRefresh={() => void refreshTime()}
          delayClass="[animation-delay:200ms]"
        />
      </div>

      <footer className="mt-10 text-xs tracking-wide text-ink-400 sm:text-sm">
        Azure Hub · Frontend Spoke · Backend Spoke · Azure SQL · Tailwind UI
      </footer>
    </div>
  );
}
