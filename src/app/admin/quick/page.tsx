"use client";

import { useEffect, useMemo, useState } from "react";
import { collection, doc, onSnapshot, setDoc } from "firebase/firestore";
import { db } from "@/lib/firebase";
import Link from "next/link";

type Team = {
  id: string;
  name: string;
  hitRate?: number;
  totalDeductions?: number;
  attempts?: number;
};

type Attempt = {
  id: string;
  teamId: string;
  type: "stunt" | "fall" | "bubble" | "tumble" | "touch" | "mess";
  deduction?: number;
  timestamp: number;
};

type InstallPromptEvent = Event & {
  prompt?: () => Promise<void>;
};

function clampNonNegative(n: number | undefined): number {
  if (!Number.isFinite(n as number)) return 0;
  return Math.max(0, (n as number));
}

export default function QuickAdminPage() {
  const [teams, setTeams] = useState<Team[]>([]);
  const [installPrompt, setInstallPrompt] = useState<InstallPromptEvent | null>(null);
  const [attempts, setAttempts] = useState<Attempt[]>([]);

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

  // Load attempts for hit rate calculation
  useEffect(() => {
    const col = collection(db, "attempts");
    const unsub = onSnapshot(col, (snap) => {
      const list: Attempt[] = snap.docs.map((d) => {
        const data = d.data() as Record<string, unknown>;
        return {
          id: d.id,
          teamId: (data.teamId as string) ?? "",
          type: (data.type as Attempt["type"]) ?? "stunt",
          deduction: typeof data.deduction === "number" ? (data.deduction as number) : undefined,
          timestamp: (data.timestamp as number) ?? Date.now(),
        };
      });
      setAttempts(list);
    });
    return () => unsub();
  }, []);

  const totals = useMemo(() => {
    const sumDeductions = teams.reduce((s, t) => s + (t.totalDeductions ?? 0), 0);
    // Calculate hit rate from attempts: (stunts / total attempts) * 100
    const totalStunts = attempts.filter((a) => a.type === "stunt").length;
    const totalAttempts = attempts.length;
    const overallHitRate = totalAttempts > 0 ? (totalStunts / totalAttempts) * 100 : 0;

    // Calculate per-team hit rates
    const teamHitRates = teams.map((team) => {
      const teamAttempts = attempts.filter((a) => a.teamId === team.id);
      const teamStunts = teamAttempts.filter((a) => a.type === "stunt").length;
      const teamTotal = teamAttempts.length;
      return {
        teamId: team.id,
        hitRate: teamTotal > 0 ? (teamStunts / teamTotal) * 100 : 0,
        attempts: teamTotal,
        deductions: teamAttempts.reduce((sum, a) => sum + (a.deduction || 0), 0),
      };
    });

    return {
      sumAttempts: totalAttempts,
      sumDeductions,
      overallHitRate,
      teamHitRates,
    };
  }, [teams, attempts]);

  async function setTeam(id: string, updates: Partial<Team>) {
    try {
      await setDoc(doc(db, "teams", id), updates, { merge: true });
    } catch (error) {
      console.error("Failed to update team:", error);
    }
  }

  function adjustAttempts(id: string, delta: number) {
    const team = teams.find((t) => t.id === id);
    const next = clampNonNegative((team?.attempts ?? 0) + delta);
    setTeam(id, { attempts: next });
  }

  function adjustDeductions(id: string, delta: number) {
    const team = teams.find((t) => t.id === id);
    const next = clampNonNegative((team?.totalDeductions ?? 0) + delta);
    setTeam(id, { totalDeductions: Number(next.toFixed(3)) });
  }

  return (
    <div className="min-h-screen p-8 sm:p-12" style={{ backgroundColor: "#000" }}>
      <div className="max-w-7xl mx-auto">
        <h1 className="text-3xl font-semibold mb-6">
          <span className="text-[var(--accent)]">Quick</span> Stats
        </h1>

        <div className="flex items-center justify-between mb-6">
          <div className="flex gap-4">
            <Link href="/admin/track" className="btn">
              Track Attempts
            </Link>
            <Link href="/seed" className="btn">
              Seed Teams
            </Link>
          </div>
          {installPrompt ? (
            <button
              className="btn"
              onClick={async () => {
                await installPrompt.prompt?.();
                setInstallPrompt(null);
              }}
            >
              Install app
            </button>
          ) : (
            <span className="opacity-60 text-sm">
              Tip: Use your browser&apos;s &quot;Install app&quot; to add this to your home screen.
            </span>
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
            <div className="text-sm opacity-70">Overall Hit Rate</div>
            <div className="text-3xl font-bold text-[var(--accent)]">{Math.round(totals.overallHitRate)}%</div>
          </div>
          <div className="card p-4">
            <div className="text-sm opacity-70">Teams</div>
            <div className="text-3xl font-bold">{teams.length}</div>
          </div>
        </div>

        <div className="grid grid-cols-1 gap-3">
          {teams.map((t) => (
            <div key={t.id} className="card p-4 grid grid-cols-1 md:grid-cols-7 gap-3 items-center">
              <div className="md:col-span-2">
                <div className="font-medium">{t.name}</div>
                <div className="text-xs opacity-60">{t.id}</div>
              </div>

              <div>
                <div className="text-sm opacity-70">Attempts</div>
                <div className="flex items-center gap-2">
                  <button className="btn" onClick={() => adjustAttempts(t.id, -10)}>
                    -10
                  </button>
                  <button className="btn" onClick={() => adjustAttempts(t.id, -1)}>
                    -1
                  </button>
                  <div className="w-16 text-center">{t.attempts ?? 0}</div>
                  <button className="btn" onClick={() => adjustAttempts(t.id, +1)}>
                    +1
                  </button>
                  <button className="btn" onClick={() => adjustAttempts(t.id, +10)}>
                    +10
                  </button>
                </div>
              </div>

              <div>
                <div className="text-sm opacity-70">Deductions</div>
                <div className="flex items-center gap-2">
                  <button className="btn" onClick={() => adjustDeductions(t.id, -0.1)}>
                    -0.1
                  </button>
                  <button className="btn" onClick={() => adjustDeductions(t.id, -0.01)}>
                    -0.01
                  </button>
                  <div className="w-16 text-center">{(t.totalDeductions ?? 0).toFixed(2)}</div>
                  <button className="btn" onClick={() => adjustDeductions(t.id, +0.01)}>
                    +0.01
                  </button>
                  <button className="btn" onClick={() => adjustDeductions(t.id, +0.1)}>
                    +0.1
                  </button>
                </div>
              </div>

              <div>
                <div className="text-sm opacity-70">Hit Rate</div>
                <div className="w-16 text-center text-[var(--accent)] font-semibold">
                  {(() => {
                    const teamStats = totals.teamHitRates.find((ts) => ts.teamId === t.id);
                    return teamStats ? `${Math.round(teamStats.hitRate)}%` : "—";
                  })()}
                </div>
              </div>

              <div>
                <div className="text-sm opacity-70">Attempts</div>
                <div className="w-16 text-center">
                  {(() => {
                    const teamStats = totals.teamHitRates.find((ts) => ts.teamId === t.id);
                    return teamStats?.attempts ?? 0;
                  })()}
                </div>
              </div>

              <div>
                <div className="text-sm opacity-70">Deductions</div>
                <div className="w-16 text-center">
                  {(() => {
                    const teamStats = totals.teamHitRates.find((ts) => ts.teamId === t.id);
                    return teamStats?.deductions.toFixed(2) ?? "0.00";
                  })()}
                </div>
              </div>

              <div className="text-right">
                <Link href={`/signage/team/${t.id}/overview`} className="btn">
                  View
                </Link>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}


