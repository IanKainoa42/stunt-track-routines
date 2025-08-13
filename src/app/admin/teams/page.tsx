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

function slugify(input: string): string {
  return input
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "")
    .replace(/--+/g, "-");
}

export default function AdminTeamsPage() {
  const [teams, setTeams] = useState<Team[]>([]);
  const [newName, setNewName] = useState("");
  const [savingId, setSavingId] = useState<string | null>(null);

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

  async function saveTeam(partial: Partial<Team> & { id: string }) {
    setSavingId(partial.id);
    try {
      await setDoc(doc(db, "teams", partial.id), partial, { merge: true });
    } finally {
      setSavingId(null);
    }
  }

  async function addTeam() {
    const name = newName.trim();
    if (!name) return;
    const id = slugify(name);
    await setDoc(doc(db, "teams", id), { name, hitRate: 0, totalDeductions: 0, attempts: 0 }, { merge: true });
    setNewName("");
  }

  return (
    <div className="min-h-screen p-8 sm:p-12" style={{ backgroundColor: "#000" }}>
      <div className="max-w-6xl mx-auto">
        <h1 className="text-3xl font-semibold mb-6">
          <span className="text-[var(--accent)]">Admin</span> Teams
        </h1>

        <div className="card p-4 mb-6 flex gap-2 items-end">
          <div className="flex-1">
            <label className="block text-sm opacity-70 mb-1">New team name</label>
            <input
              value={newName}
              onChange={(e) => setNewName(e.target.value)}
              placeholder="e.g., Nfinity"
              className="w-full p-2 bg-black border border-neutral-800 rounded"
            />
          </div>
          <button className="btn" onClick={addTeam}>Add</button>
        </div>

        <div className="grid grid-cols-1 gap-3">
          {teams.map((t) => (
            <div key={t.id} className="card p-4 grid grid-cols-1 md:grid-cols-6 gap-3 items-center">
              <div className="md:col-span-2">
                <div className="text-sm opacity-70">Name</div>
                <input
                  className="w-full p-2 bg-black border border-neutral-800 rounded"
                  value={t.name}
                  onChange={(e) => setTeams((prev) => prev.map((x) => (x.id === t.id ? { ...x, name: e.target.value } : x)))}
                  onBlur={() => saveTeam({ id: t.id, name: t.name })}
                />
              </div>
              <div>
                <div className="text-sm opacity-70">Hit Rate (%)</div>
                <input
                  type="number"
                  className="w-full p-2 bg-black border border-neutral-800 rounded"
                  value={t.hitRate ?? ""}
                  onChange={(e) => setTeams((prev) => prev.map((x) => (x.id === t.id ? { ...x, hitRate: e.target.value === "" ? undefined : Number(e.target.value) } : x)))}
                  onBlur={() => saveTeam({ id: t.id, hitRate: t.hitRate })}
                />
              </div>
              <div>
                <div className="text-sm opacity-70">Total Deductions</div>
                <input
                  type="number"
                  step="0.01"
                  className="w-full p-2 bg-black border border-neutral-800 rounded"
                  value={t.totalDeductions ?? ""}
                  onChange={(e) => setTeams((prev) => prev.map((x) => (x.id === t.id ? { ...x, totalDeductions: e.target.value === "" ? undefined : Number(e.target.value) } : x)))}
                  onBlur={() => saveTeam({ id: t.id, totalDeductions: t.totalDeductions })}
                />
              </div>
              <div>
                <div className="text-sm opacity-70">Attempts</div>
                <input
                  type="number"
                  className="w-full p-2 bg-black border border-neutral-800 rounded"
                  value={t.attempts ?? ""}
                  onChange={(e) => setTeams((prev) => prev.map((x) => (x.id === t.id ? { ...x, attempts: e.target.value === "" ? undefined : Number(e.target.value) } : x)))}
                  onBlur={() => saveTeam({ id: t.id, attempts: t.attempts })}
                />
              </div>
              <div className="opacity-70 text-sm">ID: {t.id}</div>
              <div className="text-right">
                <Link href={`/signage/team/${t.id}/overview`} className="btn">View</Link>
              </div>
              {savingId === t.id && <div className="col-span-full text-sm opacity-70">Saving…</div>}
            </div>
          ))}
        </div>
      </div>
    </div>
  );
}


