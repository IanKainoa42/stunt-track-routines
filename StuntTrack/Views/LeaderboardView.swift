import SwiftUI

struct LeaderboardView: View {
    @State private var teams: [Team] = Team.sampleData
    @State private var sortOption: SortOption = .hitRate
    @State private var showingSortOptions = false
    
    enum SortOption: String, CaseIterable {
        case hitRate = "Hit Rate"
        case attempts = "Attempts"
        case deductions = "Deductions"
        case name = "Name"
        case fullOutPerformance = "Full Out"
        case tumblePerformance = "Tumble Focus"
        
        var icon: String {
            switch self {
            case .hitRate: return "target"
            case .attempts: return "number.circle"
            case .deductions: return "minus.circle"
            case .name: return "textformat"
            case .fullOutPerformance: return "🏃‍♀️"
            case .tumblePerformance: return "🤸"
            }
        }
    }
    
    var sortedTeams: [Team] {
        switch sortOption {
        case .hitRate:
            return teams.sorted { ($0.hitRate ?? 0) > ($1.hitRate ?? 0) }
        case .attempts:
            return teams.sorted { ($0.attempts ?? 0) > ($1.attempts ?? 0) }
        case .deductions:
            return teams.sorted { ($0.totalDeductions ?? 0) < ($1.totalDeductions ?? 0) }
        case .name:
            return teams.sorted { $0.name < $1.name }
        case .fullOutPerformance:
            return teams.sorted { team1, team2 in
                let team1Stats = MockDataService().getRunThruStats(for: team1.id)[.fullOut]
                let team2Stats = MockDataService().getRunThruStats(for: team2.id)[.fullOut]
                let team1HitRate = team1Stats?.hitRate ?? 0
                let team2HitRate = team2Stats?.hitRate ?? 0
                return team1HitRate > team2HitRate
            }
        case .tumblePerformance:
            return teams.sorted {
 team1,
                team2 in
                let team1Stats = MockDataService().getRunThruStats(for: team1.id)[.tumbleFullOut]
                let team2Stats = MockDataService().getRunThruStats(for: team2.id)[.tumbleFullOut]
                let team1HitRate = team1Stats?.hitRate ?? 0
                let team2HitRate = team2Stats?.hitRate ?? 0
                return team1HitRate > team2HitRate
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Sort Options
                HStack {
                    Button(action: { showingSortOptions = true }) {
                        HStack {
                            Image(systemName: sortOption.icon)
                            Text("Sort by: \(sortOption.rawValue)")
                            Image(systemName: "chevron.down")
                        }
                        .foregroundColor(.blue)
                    }
                    .padding()
                    
                    Spacer()
                }
                .background(Color(.systemGray6))
                
                // Leaderboard
                List {
                    ForEach(Array(sortedTeams.enumerated()), id: \.element.id) { index, team in
                        LeaderboardRowView(
                            rank: index + 1,
                            team: team,
                            sortOption: sortOption
                        )
                    }
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("Leaderboard")
            .actionSheet(isPresented: $showingSortOptions) {
                ActionSheet(
                    title: Text("Sort Teams By"),
                    buttons: SortOption.allCases.map { option in
                        .default(Text(option.rawValue)) {
                            sortOption = option
                        }
                    } + [.cancel()]
                )
            }
            .refreshable {
                await refreshTeams()
            }
        }
    }
    
    private func refreshTeams() async {
        // TODO: Refresh teams from data source
        // This would typically fetch from a database or API
    }
}

struct LeaderboardRowView: View {
    let rank: Int
    let team: Team
    let sortOption: LeaderboardView.SortOption
    
    var rankColor: Color {
        switch rank {
        case 1: return .yellow
        case 2: return .gray
        case 3: return .brown
        default: return .clear
        }
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank
            ZStack {
                Circle()
                    .fill(rankColor)
                    .frame(width: 32, height: 32)
                
                Text("\(rank)")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(rank == 1 ? .black : .white)
            }
            
            // Team Info
            VStack(alignment: .leading, spacing: 4) {
                Text(team.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text("ID: \(team.id)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Stats
            VStack(alignment: .trailing, spacing: 4) {
                // Primary stat based on sort option
                Text(primaryStatValue)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(primaryStatColor)
                
                Text(sortOption.rawValue)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
    
    private var primaryStatValue: String {
        switch sortOption {
        case .hitRate:
            return team.formattedHitRate
        case .attempts:
            return team.formattedAttempts
        case .deductions:
            return team.formattedDeductions
        case .name:
            return team.formattedHitRate
        case .fullOutPerformance:
            let stats = MockDataService().getRunThruStats(for: team.id)[.fullOut]
            return stats?.formattedHitRate ?? "—"
        case .tumblePerformance:
                let stats = MockDataService().getRunThruStats(for: team.id)[.tumbleFullOut]
            return stats?.formattedHitRate ?? "—"
        }
    }
    
    private var primaryStatColor: Color {
        switch sortOption {
        case .hitRate:
            return .green
        case .attempts:
            return .blue
        case .deductions:
            return .red
        case .name:
            return .green
        case .fullOutPerformance:
            return .orange
        case .tumblePerformance:
            return .purple
        }
    }
}

#Preview {
    LeaderboardView()
}
