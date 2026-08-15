"use client";

type Tone = "ok" | "error" | "loading" | "idle";

const toneStyles: Record<Tone, string> = {
  ok: "bg-moss-400 shadow-[0_0_0_4px_rgba(78,184,130,0.18)]",
  error: "bg-red-400 shadow-[0_0_0_4px_rgba(248,113,113,0.15)]",
  loading: "bg-sand-400 animate-pulse-soft",
  idle: "bg-ink-500",
};

export function StatusDot({ tone }: { tone: Tone }) {
  return (
    <span
      className={`inline-block h-2.5 w-2.5 rounded-full ${toneStyles[tone]}`}
      aria-hidden
    />
  );
}
