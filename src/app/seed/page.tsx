"use client";

import { useCallback, useMemo, useState } from "react";
import { collection, doc, setDoc } from "firebase/firestore";
import { db } from "@/lib/firebase";

type TeamSeed = { id: string; name: string };

function slugify(input: string): string {
  return input
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "")
    .replace(/--+/g, "-");
}

export default function SeedPage() {
  const [status, setStatus] = useState<string>("");
  const [done, setDone] = useState<string[]>([]);
  const [error, setError] = useState<string | null>(null);

  const teams: TeamSeed[] = useMemo(
    () =>
      [
        "Nfinity",
        "Lady A",
        "Resistance",
        "Rogue 6",
        "Mini Mutiny",
        "Rebellion",
        "Senior Smack",
        "Havoc",
        "Ferocity",
        "Craze",
        "Frenzy",
        "Gossip",
        "Chaos",
        "Venom",
        "Tiny Turbulence",
        "Mini Mayhem",
        "Insidious",
        "Vicious",
      ].map((name) => ({ id: slugify(name), name })),
    []
  );

  const onSeed = useCallback(async () => {
    setStatus("Seeding...");
    setDone([]);
    setError(null);
    try {
      const col = collection(db, "teams");
      for (const team of teams) {
        await setDoc(doc(col, team.id), {
          name: team.name,
          hitRate: 0,
          totalDeductions: 0,
          attempts: 0,
        }, { merge: true });
        setDone((prev) => [...prev, team.id]);
      }
      setStatus("Done");
    } catch (e: unknown) {
      const message = e instanceof Error ? e.message : String(e);
      setError(message);
      setStatus("Failed");
    }
  }, [teams]);

  return (
    <div className="min-h-screen p-8 sm:p-12" style={{ backgroundColor: "#000" }}>
      <div className="max-w-3xl mx-auto">
        <h1 className="text-3xl font-semibold mb-6">
          <span className="text-[var(--accent)]">Seed</span> Teams
        </h1>
        <p className="opacity-80 mb-4">This will create or update the following team docs in Firestore under collection <code>teams</code>:</p>
        <ul className="mb-6 grid grid-cols-1 md:grid-cols-2 gap-2">
          {teams.map((t) => (
            <li key={t.id} className="card p-3 flex items-center justify-between">
              <span>{t.name}</span>
              <span className="opacity-70 text-sm">{t.id}</span>
            </li>
          ))}
        </ul>
        <button className="btn" onClick={onSeed}>Seed teams</button>
        {status && <div className="mt-4">Status: {status}</div>}
        {done.length > 0 && (
          <div className="mt-4 text-sm opacity-80">Seeded: {done.join(", ")}</div>
        )}
        {error && <div className="mt-4 text-red-400">Error: {error}</div>}
      </div>
    </div>
  );
}


