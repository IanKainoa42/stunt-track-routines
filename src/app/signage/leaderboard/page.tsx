"use client";

import Link from "next/link";
import { Suspense, useEffect, useState } from "react";
import { collection, onSnapshot, orderBy, query } from "firebase/firestore";
import { db } from "@/lib/firebase";
import AutoRotate from "@/components/AutoRotate";

type TeamEntry = {
  id: string;
  name: string;
  hitRate?: number;
  totalDeductions?: number;
};

export default function LeaderboardSignage() {
  const [teams, setTeams] = useState<TeamEntry[]>([]);

  useEffect(() => {
    const q = query(collection(db, "teams"), orderBy("hitRate", "desc"));
    const unsub = onSnapshot(q, (snapshot) => {
      const next: TeamEntry[] = snapshot.docs.map((doc) => {
        const data = doc.data() as Record<string, unknown>;
        return {
          id: doc.id,
          name: (data.name as string) ?? doc.id,
          hitRate: typeof data.hitRate === "number" ? (data.hitRate as number) : undefined,
          totalDeductions: typeof data.totalDeductions === "number" ? (data.totalDeductions as number) : undefined,
        };
      });
      setTeams(next);
    });
    return () => unsub();
  }, []);

  return (
    <div className="min-h-screen p-8 sm:p-12" style={{backgroundColor: "#000"}}>
      <Suspense fallback={null}>
        <AutoRotate nextUrl="/signage/team/demo/overview" />
      </Suspense>
      <div className="max-w-6xl mx-auto">
        <h1 className="text-3xl font-semibold mb-6">
          <span className="text-[var(--accent)]">Leaderboard</span>
        </h1>
        <div className="grid grid-cols-1 gap-3">
          {(teams.length > 0 ? teams : [
            { id: "alpha", name: "CheerForce Alpha", hitRate: 92, totalDeductions: 1.0 },
            { id: "bravo", name: "CheerForce Bravo", hitRate: 88, totalDeductions: 1.5 },
            { id: "charlie", name: "CheerForce Charlie", hitRate: 84, totalDeductions: 2.0 },
          ]).map((team) => (
            <div key={team.id} className="card p-4 flex items-center justify-between">
              <div className="text-lg font-medium">{team.name}</div>
              <div className="flex items-center gap-6">
                <div className="text-[var(--accent)] font-semibold">
                  Hit Rate: {typeof team.hitRate === "number" ? `${Math.round(team.hitRate)}%` : "—"}
                </div>
                <div className="opacity-80">
                  Deductions: {typeof team.totalDeductions === "number" ? team.totalDeductions.toFixed(2) : "—"}
                </div>
              </div>
            </div>
          ))}
        </div>
        <div className="mt-6 opacity-60 text-sm">
          <Link href="/">Back</Link>
        </div>
      </div>
    </div>
  );
}

