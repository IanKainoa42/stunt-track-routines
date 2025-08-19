import SwiftUI

struct TeamListView: View {
    @EnvironmentObject private var dataService: DataService
    @State private var searchText = ""
    @State private var showingAddTeam = false
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""
    
    var filteredTeams: [Team] {
        if searchText.isEmpty {
            return dataService.teams
        } else {
            return dataService.teams.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationView {
            List {
                ForEach(filteredTeams) { team in
                    NavigationLink(destination: TeamDetailView(team: team)) {
                        TeamRowView(team: team)
                    }
                }
                .onDelete(perform: deleteTeams)
            }
            .navigationTitle("Teams")
            .searchable(text: $searchText, prompt: "Search teams")
            .refreshable {
                await refreshTeams()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddTeam = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddTeam) {
                AddTeamView()
            }
            .alert("Error", isPresented: $showingErrorAlert) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private func refreshTeams() async {
        do {
            let _ = try await dataService.fetchTeams()
        } catch {
            await MainActor.run {
                errorMessage = "Failed to refresh teams: \(error.localizedDescription)"
                showingErrorAlert = true
            }
        }
    }
    
    private func deleteTeams(offsets: IndexSet) {
        let teamsToDelete = offsets.map { filteredTeams[$0] }
        
        Task {
            for team in teamsToDelete {
                do {
                    try await dataService.deleteTeam(team.id)
                } catch {
                    await MainActor.run {
                        errorMessage = "Failed to delete team \(team.name): \(error.localizedDescription)"
                        showingErrorAlert = true
                    }
                    break
                }
            }
        }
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

struct AddTeamView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var dataService: DataService
    @State private var teamName = ""
    @State private var isSaving = false
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Team Information") {
                    TextField("Team Name", text: $teamName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                
                Section {
                    Button(action: saveTeam) {
                        HStack {
                            Spacer()
                            if isSaving {
                                ProgressView()
                                    .scaleEffect(0.8)
                                Text("Saving...")
                            } else {
                                Text("Save Team")
                                    .fontWeight(.semibold)
                            }
                            Spacer()
                        }
                    }
                    .disabled(teamName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSaving)
                }
            }
            .navigationTitle("Add Team")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Error", isPresented: $showingErrorAlert) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private func saveTeam() {
        let name = teamName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        
        isSaving = true
        
        let team = Team(
            id: name.lowercased().replacingOccurrences(of: " ", with: "-"),
            name: name
        )
        
        Task {
            do {
                try await dataService.saveTeam(team)
                await MainActor.run {
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to save team: \(error.localizedDescription)"
                    showingErrorAlert = true
                    isSaving = false
                }
            }
        }
    }
}

#Preview {
    TeamListView()
        .environmentObject(MockDataService())
}
