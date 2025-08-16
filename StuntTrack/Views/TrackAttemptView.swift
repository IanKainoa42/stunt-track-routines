import SwiftUI

struct TrackAttemptView: View {
    @EnvironmentObject private var dataService: DataService
    @State private var selectedTeam: Team?
    @State private var selectedType: AttemptType = .stunt
    @State private var deduction: String = ""
    @State private var notes: String = ""
    @State private var showingTeamPicker = false
    @State private var showingSuccessAlert = false
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""
    @State private var isSaving = false
    
    @AppStorage("defaultDeduction") private var defaultDeduction = 0.5
    
    var body: some View {
        NavigationView {
            Form {
                // Team Selection
                Section("Team") {
                    HStack {
                        if let selectedTeam = selectedTeam {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(selectedTeam.name)
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                Text("Hit Rate: \(selectedTeam.formattedHitRate)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        } else {
                            Text("Select a team")
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Button("Change") {
                            showingTeamPicker = true
                        }
                        .foregroundColor(.blue)
                    }
                }
                
                // Attempt Type Selection
                Section("Attempt Type") {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        ForEach(AttemptType.allCases, id: \.self) { type in
                            AttemptTypeButton(
                                type: type,
                                isSelected: selectedType == type,
                                action: { selectedType = type }
                            )
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                // Deduction Input
                Section("Deduction (Optional)") {
                    HStack {
                        TextField("0.00", text: $deduction)
                            .keyboardType(.decimalPad)
                        
                        if !deduction.isEmpty {
                            Button("Clear") {
                                deduction = ""
                            }
                            .foregroundColor(.red)
                        }
                        
                        Button("Default") {
                            deduction = String(format: "%.2f", defaultDeduction)
                        }
                        .foregroundColor(.blue)
                    }
                }
                
                // Notes Input
                Section("Notes (Optional)") {
                    TextField("Any additional details...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                // Log Button
                Section {
                    Button(action: logAttempt) {
                        HStack {
                            Spacer()
                            if isSaving {
                                ProgressView()
                                    .scaleEffect(0.8)
                                Text("Logging...")
                            } else {
                                Text("Log Attempt")
                                    .fontWeight(.semibold)
                            }
                            Spacer()
                        }
                    }
                    .disabled(selectedTeam == nil || isSaving)
                    .foregroundColor(selectedTeam == nil || isSaving ? .secondary : .blue)
                }
            }
            .navigationTitle("Track Attempt")
            .sheet(isPresented: $showingTeamPicker) {
                TeamPickerView(teams: dataService.teams, selectedTeam: $selectedTeam)
            }
            .alert("Attempt Logged", isPresented: $showingSuccessAlert) {
                Button("OK") {
                    resetForm()
                }
            } message: {
                Text("Your attempt has been successfully logged.")
            }
            .alert("Error", isPresented: $showingErrorAlert) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
            .onAppear {
                if selectedTeam == nil && !dataService.teams.isEmpty {
                    selectedTeam = dataService.teams.first
                }
            }
            .refreshable {
                await refreshData()
            }
        }
    }
    
    private func logAttempt() {
        guard let team = selectedTeam else { return }
        
        isSaving = true
        
        let attempt = Attempt(
            teamId: team.id,
            type: selectedType,
            deduction: Double(deduction),
            notes: notes.isEmpty ? nil : notes
        )
        
        Task {
            do {
                try await dataService.saveAttempt(attempt)
                await MainActor.run {
                    showingSuccessAlert = true
                    isSaving = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to log attempt: \(error.localizedDescription)"
                    showingErrorAlert = true
                    isSaving = false
                }
            }
        }
    }
    
    private func resetForm() {
        deduction = ""
        notes = ""
        selectedType = .stunt
    }
    
    private func refreshData() async {
        // Data service automatically refreshes, but we can trigger a manual refresh if needed
        print("Refreshing data...")
    }
}

struct AttemptTypeButton: View {
    let type: AttemptType
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(type.emoji)
                    .font(.title2)
                
                Text(type.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(isSelected ? Color.blue.opacity(0.2) : Color(.systemGray6))
            .foregroundColor(isSelected ? .blue : .primary)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TeamPickerView: View {
    let teams: [Team]
    @Binding var selectedTeam: Team?
    @Environment(\.dismiss) private var dismiss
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
                Button(action: {
                    selectedTeam = team
                    dismiss()
                }) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(team.name)
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            Text("Hit Rate: \(team.formattedHitRate)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        if selectedTeam?.id == team.id {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                }
                .buttonStyle(PlainButtonStyle())
            }
            .searchable(text: $searchText, prompt: "Search teams")
            .navigationTitle("Select Team")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    TrackAttemptView()
        .environmentObject(MockDataService())
}
