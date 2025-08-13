"use client";

import { useEffect, useMemo, useState } from "react";
import { collection, doc, onSnapshot, setDoc } from "firebase/firestore";
import { db } from "@/lib/firebase";

type Team = {
  id: string;
  name: string;
  hitRate?: number; // percent 0-100
  totalDeductions?: number; // points
  attempts?: number; // count
};

function clampNonNegative(n: number | undefined): number {
  if (!Number.isFinite(n as number)) return 0;
  return Math.max(0, (n as number));
}

export default function QuickAdminPage() {
  const [teams, setTeams] = useState<Team[]>([]);
  const [saving, setSaving] = useState<string | null>(null);
  const [installPrompt, setInstallPrompt] = useState<any>(null);

  useEffect(() => {
    const col = collection(db, "teams");
    const unsub = onSnapshot(col, (snap) => {
      const list: Team[] = snap.docs.map((d) => {
        const data = d.data() as Record<string, unknown>;
        return {
          id: d.id,
          name: (data.name as string) ?? d.id,
          hitRate: typeof data.hitRate === "number" ? (data.hitRate as number) : undefined,
          totalDeductions: typeof data.totalDeductions === "number" ? (data.totalDeductions as number) : undefined,
          attempts: typeof data.attempts === "number" ? (data.attempts as number) : undefined,
        };
      });
      setTeams(list);
    });
    return () => unsub();
  }, []);

  useEffect(() => {
    const onBeforeInstall = (e: Event) => {
      e.preventDefault();
      // @ts-expect-error - store the event for user gesture
      setInstallPrompt(e);
    };
    window.addEventListener("beforeinstallprompt", onBeforeInstall as any);
    return () => window.removeEventListener("beforeinstallprompt", onBeforeInstall as any);
  }, []);

  const totals = useMemo(() => {
    const sumAttempts = teams.reduce((s, t) => s + (t.attempts ?? 0), 0);
    const sumDeductions = teams.reduce((s, t) => s + (t.totalDeductions ?? 0), 0);
    const weightedHit = (() => {
      const w = teams.reduce((acc, t) => acc + ((t.hitRate ?? 0) * (t.attempts ?? 0)), 0);
      return sumAttempts > 0 ? w / sumAttempts : 0;
    })();
    const avgHit = teams.length > 0 ? teams.reduce((s, t) => s + (t.hitRate ?? 0), 0) / teams.length : 0;
    return { sumAttempts, sumDeductions, weightedHit, avgHit };
  }, [teams]);

  async function setTeam(id: string, updates: Partial<Team>) {
    setSaving(id);
    try {
      await setDoc(doc(db, "teams", id), updates, { merge: true });
    } finally {
      setSaving(null);
    }
  }

  function adjustAttempts(id: string, delta: number) {
    const team = teams.find(t => t.id === id);
    const next = clampNonNegative((team?.attempts ?? 0) + delta);
    setTeam(id, { attempts: next });
  }

  function adjustDeductions(id: string, delta: number) {
    const team = teams.find(t => t.id === id);
    const next = clampNonNegative((team?.totalDeductions ?? 0) + delta);
    setTeam(id, { totalDeductions: Number(next.toFixed(3)) });
  }

  function setHitRate(id: string, value: number | undefined) {
    const v = value;
    if (typeof v !== "number" || !Number.isFinite(v)) {
      setTeam(id, { hitRate: undefined });
      return;
    }
    setTeam(id, { hitRate: Math.max(0, Math.min(100, Math.round(v))) });
  }

  return (
    <div className="min-h-screen p-8 sm:p-12" style={{ backgroundColor: "#000" }}>
      <div className="max-w-7xl mx-auto">
        <h1 className="text-3xl font-semibold mb-6"><span className="text-[var(--accent)]">Quick</span> Stats</h1>

        <div className="mb-4">
          {installPrompt ? (
            <button
              className="btn"
              onClick={async () => {
                // @ts-expect-error - custom prompt API
                await installPrompt.prompt?.();
                setInstallPrompt(null);
              }}
            >Install app</button>
          ) : (
            <span className="opacity-60 text-sm">Tip: Use your browser's "Install app" to add this to your home screen.</span>
          )}
        </div>

        <div className="grid grid-cols-1 md:grid-cols-4 gap-4 mb-6">
          <div className="card p-4">
            <div className="text-sm opacity-70">Total Attempts</div>
            <div className="text-3xl font-bold">{totals.sumAttempts}</div>
          </div>
          <div className="card p-4">
            <div className="text-sm opacity-70">Total Deductions</div>
            <div className="text-3xl font-bold">{totals.sumDeductions.toFixed(2)}</div>
          </div>
          <div className="card p-4">
            <div className="text-sm opacity-70">Weighted Hit Rate</div>
            <div className="text-3xl font-bold text-[var(--accent)]">{Math.round(totals.weightedHit)}%</div>
          </div>
          <div className="card p-4">
            <div className="text-sm opacity-70">Average Hit Rate</div>
            <div className="text-3xl font-bold">{Math.round(totals.avgHit)}%</div>
          </div>
        </div>

        <div className="grid grid-cols-1 gap-3">
          {teams.map(t => (
            <div key={t.id} className="card p-4 grid grid-cols-1 md:grid-cols-6 gap-3 items-center">
              <div className="md:col-span-2">
                <div className="font-medium">{t.name}</div>
                <div className="text-xs opacity-60">{t.id}</div>
              </div>

              <div>
                <div className="text-sm opacity-70">Attempts</div>
                <div className="flex items-center gap-2">
                  <button className="btn" onClick={() => adjustAttempts(t.id, -10)}>-10</button>
                  <button className="btn" onClick={() => adjustAttempts(t.id, -1)}>-1</button>
                  <div className="w-16 text-center">{t.attempts ?? 0}</div>
                  <button className="btn" onClick={() => adjustAttempts(t.id, +1)}>+1</button>
                  <button className="btn" onClick={() => adjustAttempts(t.id, +10)}>+10</button>
                </div>
              </div>

              <div>
                <div className="text-sm opacity-70">Deductions</div>
                <div className="flex items-center gap-2">
                  <button className="btn" onClick={() => adjustDeductions(t.id, -0.1)}>-0.1</button>
                  <button className="btn" onClick={() => adjustDeductions(t.id, -0.01)}>-0.01</button>
                  <div className="w-20 text-center">{(t.totalDeductions ?? 0).toFixed(2)}</div>
                  <button className="btn" onClick={() => adjustDeductions(t.id, +0.01)}>+0.01</button>
                  <button className="btn" onClick={() => adjustDeductions(t.id, +0.1)}>+0.1</button>
                </div>
              </div>

              <div>
                <div className="text-sm opacity-70">Hit Rate</div>
                <div className="flex items-center gap-2">
                  <button className="btn" onClick={() => setHitRate(t.id, clampNonNegative((t.hitRate ?? 0) - 5))}>-5</button>
                  <button className="btn" onClick={() => setHitRate(t.id, clampNonNegative((t.hitRate ?? 0) - 1))}>-1</button>
                  <div className="w-16 text-center">{typeof t.hitRate === "number" ? `${Math.round(t.hitRate)}%` : "—"}</div>
                  <button className="btn" onClick={() => setHitRate(t.id, clampNonNegative((t.hitRate ?? 0) + 1))}>+1</button>
                  <button className="btn" onClick={() => setHitRate(t.id, clampNonNegative((t.hitRate ?? 0) + 5))}>+5</button>
                </div>
              </div>

              {saving === t.id && <div className="col-span-full text-sm opacity-70">Saving…</div>}
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}


