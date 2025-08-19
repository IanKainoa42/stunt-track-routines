import SwiftUI

struct TeamRosterView: View {
    let team: Team
    @EnvironmentObject private var dataService: DataService
    @State private var showingAddAthlete = false
    @State private var searchText = ""
    
    var filteredAthletes: [Athlete] {
        if searchText.isEmpty {
            return team.athletes
        } else {
            return team.athletes.filter { 
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                ($0.number?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
    }
    
    var body: some View {
        List {
            Section {
                ForEach(filteredAthletes) { athlete in
                    AthleteRowView(athlete: athlete)
                }
            } header: {
                HStack {
                    Text("Athletes (\(team.athletes.count))")
                    Spacer()
                    Button("Add Athlete") {
                        showingAddAthlete = true
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search athletes")
        .navigationTitle("\(team.name) Roster")
        .sheet(isPresented: $showingAddAthlete) {
            AddAthleteView(teamId: team.id)
        }
    }
}

struct AthleteRowView: View {
    let athlete: Athlete
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(athlete.position.emoji)
                        .font(.title3)
                    
                    Text(athlete.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    if let number = athlete.number {
                        Text("#\(number)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.gray.opacity(0.2))
                            .cornerRadius(4)
                    }
                }
                
                Text(athlete.position.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button("View Stats") {
                // TODO: Navigate to athlete stats view
            }
            .font(.caption)
            .foregroundColor(.blue)
        }
        .padding(.vertical, 4)
    }
}

struct AddAthleteView: View {
    let teamId: String
    @EnvironmentObject private var dataService: DataService
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var number = ""
    @State private var position: AthletePosition = .base
    @State private var isSaving = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Athlete Information") {
                    TextField("Name", text: $name)
                    
                    TextField("Number (Optional)", text: $number)
                    
                    Picker("Position", selection: $position) {
                        ForEach(AthletePosition.allCases, id: \.self) { position in
                            HStack {
                                Text(position.emoji)
                                Text(position.displayName)
                            }
                            .tag(position)
                        }
                    }
                }
            }
            .navigationTitle("Add Athlete")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveAthlete()
                    }
                    .disabled(name.isEmpty || isSaving)
                }
            }
        }
    }
    
    private func saveAthlete() {
        guard !name.isEmpty else { return }
        
        isSaving = true
        
        let athlete = Athlete(
            name: name,
            number: number.isEmpty ? nil : number,
            position: position,
            teamId: teamId
        )
        
        Task {
            do {
                try await dataService.saveAthlete(athlete)
                await MainActor.run {
                    isSaving = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    isSaving = false
                    // TODO: Show error alert
                }
            }
        }
    }
}

#Preview {
    NavigationView {
        TeamRosterView(team: Team.sampleData[0])
            .environmentObject(MockDataService())
    }
}
