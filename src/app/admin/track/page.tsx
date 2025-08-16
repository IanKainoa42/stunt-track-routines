"use client";

import { useEffect, useState } from "react";
import { collection, doc, onSnapshot, addDoc, deleteDoc } from "firebase/firestore";
import { db } from "@/lib/firebase";
import Link from "next/link";

type Team = {
  id: string;
  name: string;
};

type Attempt = {
  id: string;
  teamId: string;
  type: "stunt" | "fall" | "bubble" | "tumble" | "touch" | "mess";
  deduction?: number;
  timestamp: number;
  notes?: string;
};

const ATTEMPT_TYPES = [
  { value: "stunt", label: "Stunt", color: "text-green-400" },
  { value: "fall", label: "Fall", color: "text-red-400" },
  { value: "bubble", label: "Bubble", color: "text-yellow-400" },
  { value: "tumble", label: "Tumble Touch", color: "text-orange-400" },
  { value: "mess", label: "Mess", color: "text-purple-400" },
] as const;

export default function TrackAttemptsPage() {
  const [teams, setTeams] = useState<Team[]>([]);
  const [attempts, setAttempts] = useState<Attempt[]>([]);
  const [selectedTeam, setSelectedTeam] = useState<string>("");
  const [selectedType, setSelectedType] = useState<Attempt["type"]>("stunt");
  const [deduction, setDeduction] = useState<string>("");
  const [notes, setNotes] = useState<string>("");
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    const col = collection(db, "teams");
    const unsub = onSnapshot(col, (snap) => {
      const list: Team[] = snap.docs.map((d) => {
        const data = d.data() as Record<string, unknown>;
        return {
          id: d.id,
          name: (data.name as string) ?? d.id,
        };
      });
      setTeams(list);
      if (list.length > 0 && !selectedTeam) {
        setSelectedTeam(list[0].id);
      }
    });
    return () => unsub();
  }, [selectedTeam]);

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
          notes: (data.notes as string) ?? "",
        };
      });
      setAttempts(list.sort((a, b) => b.timestamp - a.timestamp));
    });
    return () => unsub();
  }, []);

  async function logAttempt() {
    if (!selectedTeam) return;
    
    setSaving(true);
    try {
      await addDoc(collection(db, "attempts"), {
        teamId: selectedTeam,
        type: selectedType,
        deduction: deduction ? Number(deduction) : undefined,
        timestamp: Date.now(),
        notes: notes.trim() || undefined,
      });
      
      // Reset form
      setDeduction("");
      setNotes("");
    } finally {
      setSaving(false);
    }
  }

  async function deleteAttempt(id: string) {
    await deleteDoc(doc(db, "attempts", id));
  }

  const recentAttempts = attempts.slice(0, 20);
  const teamAttempts = attempts.filter(a => a.teamId === selectedTeam);

  return (
    <div className="min-h-screen p-8 sm:p-12" style={{ backgroundColor: "#000" }}>
      <div className="max-w-7xl mx-auto">
        <div className="flex items-center justify-between mb-6">
          <h1 className="text-3xl font-semibold">
            <span className="text-[var(--accent)]">Track</span> Attempts
          </h1>
          <Link href="/admin/quick" className="btn">
            Back to Quick Stats
          </Link>
        </div>

        <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
          {/* Log Attempt Form */}
          <div className="card p-6">
            <h2 className="text-xl font-semibold mb-4">Log New Attempt</h2>
            
            <div className="space-y-4">
              <div>
                <label className="block text-sm opacity-70 mb-2">Team</label>
                <select
                  value={selectedTeam}
                  onChange={(e) => setSelectedTeam(e.target.value)}
                  className="w-full p-3 bg-black border border-neutral-800 rounded"
                >
                  {teams.map((team) => (
                    <option key={team.id} value={team.id}>
                      {team.name}
                    </option>
                  ))}
                </select>
              </div>

              <div>
                <label className="block text-sm opacity-70 mb-2">Attempt Type</label>
                <div className="grid grid-cols-2 gap-2">
                  {ATTEMPT_TYPES.map((type) => (
                    <button
                      key={type.value}
                      onClick={() => setSelectedType(type.value)}
                      className={`p-3 border rounded transition ${
                        selectedType === type.value
                          ? "border-[var(--accent)] bg-[var(--accent)] bg-opacity-20"
                          : "border-neutral-800 hover:border-neutral-600"
                      }`}
                    >
                      <span className={type.color}>{type.label}</span>
                    </button>
                  ))}
                </div>
              </div>

              <div>
                <label className="block text-sm opacity-70 mb-2">
                  Deduction (optional)
                </label>
                <input
                  type="number"
                  step="0.01"
                  min="0"
                  value={deduction}
                  onChange={(e) => setDeduction(e.target.value)}
                  placeholder="0.00"
                  className="w-full p-3 bg-black border border-neutral-800 rounded"
                />
              </div>

              <div>
                <label className="block text-sm opacity-70 mb-2">
                  Notes (optional)
                </label>
                <textarea
                  value={notes}
                  onChange={(e) => setNotes(e.target.value)}
                  placeholder="Any additional details..."
                  rows={3}
                  className="w-full p-3 bg-black border border-neutral-800 rounded"
                />
              </div>

              <button
                onClick={logAttempt}
                disabled={saving || !selectedTeam}
                className="btn w-full disabled:opacity-50"
              >
                {saving ? "Logging..." : "Log Attempt"}
              </button>
            </div>
          </div>

          {/* Recent Attempts */}
          <div className="card p-6">
            <h2 className="text-xl font-semibold mb-4">Recent Attempts</h2>
            
            <div className="space-y-2 max-h-96 overflow-y-auto">
              {recentAttempts.map((attempt) => {
                const team = teams.find(t => t.id === attempt.teamId);
                const typeInfo = ATTEMPT_TYPES.find(t => t.value === attempt.type);
                
                return (
                  <div key={attempt.id} className="flex items-center justify-between p-3 border border-neutral-800 rounded">
                    <div className="flex-1">
                      <div className="flex items-center gap-2">
                        <span className={`text-sm ${typeInfo?.color}`}>
                          {typeInfo?.label}
                        </span>
                        <span className="opacity-70">•</span>
                        <span className="font-medium">{team?.name || attempt.teamId}</span>
                        {attempt.deduction && (
                          <>
                            <span className="opacity-70">•</span>
                            <span className="text-red-400">-{attempt.deduction}</span>
                          </>
                        )}
                      </div>
                      {attempt.notes && (
                        <div className="text-sm opacity-70 mt-1">{attempt.notes}</div>
                      )}
                      <div className="text-xs opacity-50 mt-1">
                        {new Date(attempt.timestamp).toLocaleTimeString()}
                      </div>
                    </div>
                    <button
                      onClick={() => deleteAttempt(attempt.id)}
                      className="text-red-400 hover:text-red-300 text-sm"
                    >
                      ×
                    </button>
                  </div>
                );
              })}
            </div>
          </div>
        </div>

        {/* Team Summary */}
        {selectedTeam && (
          <div className="card p-6 mt-8">
            <h2 className="text-xl font-semibold mb-4">
              {teams.find(t => t.id === selectedTeam)?.name} Summary
            </h2>
            
            <div className="grid grid-cols-2 md:grid-cols-5 gap-4">
              {ATTEMPT_TYPES.map((type) => {
                const count = teamAttempts.filter(a => a.type === type.value).length;
                const deductions = teamAttempts
                  .filter(a => a.type === type.value)
                  .reduce((sum, a) => sum + (a.deduction || 0), 0);
                
                return (
                  <div key={type.value} className="text-center">
                    <div className={`text-2xl font-bold ${type.color}`}>{count}</div>
                    <div className="text-sm opacity-70">{type.label}</div>
                    {deductions > 0 && (
                      <div className="text-xs text-red-400">-{deductions.toFixed(2)}</div>
                    )}
                  </div>
                );
              })}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}

