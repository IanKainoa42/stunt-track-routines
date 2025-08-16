import SwiftUI

struct TeamListView: View {
    @State private var teams: [Team] = Team.sampleData
    @State private var searchText = ""
    
    var filteredTeams: [Team] {
        if searchText.isEmpty {
            return teams
        } else {
            return teams.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationView {
            List(filteredTeams) { team in
                NavigationLink(destination: TeamDetailView(team: team)) {
                    TeamRowView(team: team)
                }
            }
            .navigationTitle("Teams")
            .searchable(text: $searchText, prompt: "Search teams")
            .refreshable {
                // TODO: Refresh teams from data source
                await refreshTeams()
            }
        }
    }
    
    private func refreshTeams() async {
        // TODO: Implement refresh logic
        // This would typically fetch from a database or API
    }
}

struct TeamRowView: View {
    let team: Team
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(team.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text(team.formattedHitRate)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
            }
            
            HStack {
                Label("\(team.formattedAttempts) attempts", systemImage: "target")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Label("\(team.formattedDeductions) deductions", systemImage: "minus.circle")
                    .font(.caption)
                    .foregroundColor(.red)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    TeamListView()
}
