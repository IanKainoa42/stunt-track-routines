import SwiftUI

struct TrackAttemptView: View {
    @State private var selectedTeam: Team?
    @State private var selectedType: AttemptType = .stunt
    @State private var deduction: String = ""
    @State private var notes: String = ""
    @State private var showingTeamPicker = false
    @State private var showingSuccessAlert = false
    @State private var teams: [Team] = Team.sampleData
    
    var body: some View {
        NavigationView {
            Form {
                // Team Selection
                Section("Team") {
                    HStack {
                        if let selectedTeam = selectedTeam {
                            Text(selectedTeam.name)
                                .foregroundColor(.primary)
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
                            Text("Log Attempt")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                    .disabled(selectedTeam == nil)
                    .foregroundColor(selectedTeam == nil ? .secondary : .blue)
                }
            }
            .navigationTitle("Track Attempt")
            .sheet(isPresented: $showingTeamPicker) {
                TeamPickerView(teams: teams, selectedTeam: $selectedTeam)
            }
            .alert("Attempt Logged", isPresented: $showingSuccessAlert) {
                Button("OK") {
                    resetForm()
                }
            } message: {
                Text("Your attempt has been successfully logged.")
            }
            .onAppear {
                if selectedTeam == nil && !teams.isEmpty {
                    selectedTeam = teams.first
                }
            }
        }
    }
    
    private func logAttempt() {
        guard let team = selectedTeam else { return }
        
        // TODO: Save attempt to data source
        let attempt = Attempt(
            teamId: team.id,
            type: selectedType,
            deduction: Double(deduction),
            notes: notes.isEmpty ? nil : notes
        )
        
        print("Logging attempt: \(attempt)")
        
        showingSuccessAlert = true
    }
    
    private func resetForm() {
        deduction = ""
        notes = ""
        selectedType = .stunt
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
    
    var body: some View {
        NavigationView {
            List(teams) { team in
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
}
