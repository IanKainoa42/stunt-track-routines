@@
import Link from "next/link";

export default function LeaderboardSignage() {
  // Placeholder static signage view; will be wired to Firestore later
  return (
    <div className="min-h-screen p-8 sm:p-12" style={{backgroundColor: "#000"}}>
      <div className="max-w-6xl mx-auto">
        <h1 className="text-3xl font-semibold mb-6">
          <span className="text-[var(--accent)]">Leaderboard</span>
        </h1>
        <div className="grid grid-cols-1 gap-3">
          {["CheerForce Alpha","CheerForce Bravo","CheerForce Charlie"].map((name, idx) => (
            <div key={idx} className="card p-4 flex items-center justify-between">
              <div className="text-lg font-medium">{name}</div>
              <div className="flex items-center gap-6">
                <div className="text-[var(--accent)] font-semibold">Hit Rate: {90 - idx * 5}%</div>
                <div className="opacity-80">Deductions: {(idx+1)*0.5}</div>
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

