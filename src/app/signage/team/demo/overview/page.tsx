"use client";

import { Suspense, useEffect, useState } from "react";
import { doc, onSnapshot } from "firebase/firestore";
import { db } from "@/lib/firebase";
import AutoRotate from "@/components/AutoRotate";

type TeamStats = {
  name: string;
  hitRate?: number;
  totalDeductions?: number;
  attempts?: number;
};

export default function TeamOverviewDemo() {
  const [stats, setStats] = useState<TeamStats | null>(null);

  useEffect(() => {
    const ref = doc(db, "teams", "demo-cheerforce");
    const unsub = onSnapshot(ref, (snap) => {
      const data = snap.data() as Record<string, unknown> | undefined;
      if (!data) {
        setStats(null);
        return;
      }
      setStats({
        name: (data.name as string) ?? "CheerForce",
        hitRate: typeof data.hitRate === "number" ? (data.hitRate as number) : undefined,
        totalDeductions: typeof data.totalDeductions === "number" ? (data.totalDeductions as number) : undefined,
        attempts: typeof data.attempts === "number" ? (data.attempts as number) : undefined,
      });
    });
    return () => unsub();
  }, []);

  const display = stats ?? {
    name: "CheerForce",
    hitRate: 92,
    totalDeductions: 1.25,
    attempts: 135,
  };

  const deductionsPerAttempt =
    typeof display.totalDeductions === "number" && typeof display.attempts === "number" && display.attempts > 0
      ? display.totalDeductions / display.attempts
      : undefined;

  return (
    <div className="min-h-screen p-8 sm:p-12" style={{backgroundColor: "#000"}}>
      <Suspense fallback={null}>
        <AutoRotate nextUrl="/signage/leaderboard" />
      </Suspense>
      <div className="max-w-6xl mx-auto">
        <h1 className="text-3xl font-semibold mb-6">
          <span className="text-[var(--accent)]">{display.name}</span> Team Overview
        </h1>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div className="card p-4">
            <div className="text-sm opacity-70">Hit Rate</div>
            <div className="text-4xl font-bold text-[var(--accent)]">{typeof display.hitRate === "number" ? `${Math.round(display.hitRate)}%` : "—"}</div>
          </div>
          <div className="card p-4">
            <div className="text-sm opacity-70">Total Deductions</div>
            <div className="text-4xl font-bold">{typeof display.totalDeductions === "number" ? display.totalDeductions.toFixed(2) : "—"}</div>
          </div>
          <div className="card p-4">
            <div className="text-sm opacity-70">Attempts</div>
            <div className="text-4xl font-bold">{typeof display.attempts === "number" ? display.attempts : "—"}</div>
          </div>
          <div className="card p-4">
            <div className="text-sm opacity-70">Deductions per Attempt</div>
            <div className="text-4xl font-bold">{typeof deductionsPerAttempt === "number" ? deductionsPerAttempt.toFixed(3) : "—"}</div>
          </div>
        </div>
      </div>
    </div>
  );
}

