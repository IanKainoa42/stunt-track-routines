export default function Home() {
  return (
    <div className="min-h-screen p-8 sm:p-12">
      <div className="max-w-5xl mx-auto flex flex-col gap-8">
        <h1 className="text-3xl font-semibold">
          <span className="text-[var(--accent)]">Stunt Track</span> Routines
        </h1>
        <p className="opacity-80">CheerForce routines, attempts, and deductions tracking.</p>
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
          <a href="/signage/leaderboard" className="card p-6 hover:opacity-90 transition">
            <div className="text-lg font-medium">Signage: Leaderboard</div>
            <div className="text-sm opacity-70">/signage/leaderboard?season=2025&rotate=10</div>
          </a>
          <a href="/signage/team/demo/overview" className="card p-6 hover:opacity-90 transition">
            <div className="text-lg font-medium">Signage: Team Overview</div>
            <div className="text-sm opacity-70">/signage/team/[teamId]/overview</div>
          </a>
        </div>
      </div>
    </div>
  );
}
