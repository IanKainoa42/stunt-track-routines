@@
export default function TeamOverviewDemo() {
  return (
    <div className="min-h-screen p-8 sm:p-12" style={{backgroundColor: "#000"}}>
      <div className="max-w-6xl mx-auto">
        <h1 className="text-3xl font-semibold mb-6">
          <span className="text-[var(--accent)]">CheerForce</span> Team Overview
        </h1>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div className="card p-4">
            <div className="text-sm opacity-70">Hit Rate</div>
            <div className="text-4xl font-bold text-[var(--accent)]">92%</div>
          </div>
          <div className="card p-4">
            <div className="text-sm opacity-70">Total Deductions</div>
            <div className="text-4xl font-bold">1.25</div>
          </div>
          <div className="card p-4">
            <div className="text-sm opacity-70">Attempts</div>
            <div className="text-4xl font-bold">135</div>
          </div>
          <div className="card p-4">
            <div className="text-sm opacity-70">Deductions per Attempt</div>
            <div className="text-4xl font-bold">0.012</div>
          </div>
        </div>
      </div>
    </div>
  );
}

