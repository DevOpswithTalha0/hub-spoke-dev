"use client";

import { StatusDot } from "./StatusDot";

export type PanelState =
  | { status: "idle" | "loading" }
  | { status: "ok"; body: unknown }
  | { status: "error"; message: string };

type StatusCardProps = {
  title: string;
  subtitle: string;
  state: PanelState;
  onRefresh: () => void;
  delayClass?: string;
};

function formatBody(state: PanelState): string {
  if (state.status === "loading") return "Loading…";
  if (state.status === "idle") return "Waiting…";
  if (state.status === "error") return state.message;
  if (state.status === "ok") return JSON.stringify(state.body, null, 2);
  return "";
}

export function StatusCard({
  title,
  subtitle,
  state,
  onRefresh,
  delayClass = "",
}: StatusCardProps) {
  const tone =
    state.status === "ok"
      ? "ok"
      : state.status === "error"
        ? "error"
        : state.status === "loading"
          ? "loading"
          : "idle";

  const badge =
    state.status === "ok"
      ? "Healthy"
      : state.status === "error"
        ? "Failed"
        : state.status === "loading"
          ? "Checking"
          : "Idle";

  return (
    <section
      className={`flex min-h-[240px] flex-col gap-3 rounded-2xl border border-white/10 bg-gradient-to-b from-ink-800/90 to-ink-950/80 p-4 shadow-panel backdrop-blur-sm animate-rise sm:p-5 ${delayClass}`}
    >
      <header className="flex items-start justify-between gap-3">
        <div className="min-w-0">
          <div className="mb-1 flex items-center gap-2">
            <StatusDot tone={tone} />
            <h2 className="truncate text-base font-semibold tracking-tight text-ink-50">
              {title}
            </h2>
          </div>
          <p className="text-xs text-ink-300 sm:text-sm">{subtitle}</p>
        </div>
        <div className="flex shrink-0 items-center gap-2">
          <span className="hidden rounded-full border border-white/10 px-2.5 py-1 text-[11px] font-medium uppercase tracking-wide text-ink-200 sm:inline">
            {badge}
          </span>
          <button
            type="button"
            onClick={onRefresh}
            className="rounded-full border border-white/10 px-3 py-1.5 text-xs font-medium text-ink-200 transition hover:border-white/25 hover:text-ink-50"
          >
            Refresh
          </button>
        </div>
      </header>

      <pre className="flex-1 overflow-auto rounded-xl border border-white/10 bg-black/40 p-3 font-mono text-[11px] leading-relaxed text-ink-100 sm:text-xs">
        {formatBody(state)}
      </pre>
    </section>
  );
}
