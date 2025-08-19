import SwiftUI

struct TrackAttemptView: View {
    @EnvironmentObject private var dataService: DataService
    @State private var selectedTeam: Team?
    @State private var selectedRunThruType: RunThruType = .fullOut
    @State private var selectedRoutineSections: Set<UUID> = []
    @State private var deductions: [DeductionEntry] = []
    @State private var notes: String = ""
    @State private var showingTeamPicker = false
    @State private var showingDeductionEditor = false
    @State private var showingSuccessAlert = false
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""
    @State private var isSaving = false
    
    // Computed properties for routine data
    private var teamRoutineTemplate: RoutineTemplate? {
        guard let teamId = selectedTeam?.id else { return nil }
        return dataService.routineTemplates.first { $0.teamId == teamId }
    }
    
    private var availableSkillCategories: [SkillCategory] {
        guard let template = teamRoutineTemplate else { return [] }
        
        // If using predefined run thru types, return those categories
        if selectedRunThruType != .sectionPractice {
            return selectedRunThruType.includedSkillCategories
        }
        
        // If using section practice, return categories from selected sections
        let categories = template.sections
            .filter { selectedRoutineSections.contains($0.id) }
            .flatMap { $0.components }
            .map { $0.category }
        return Array(Set(categories)).sorted { $0.displayName < $1.displayName }
    }
    
    private var totalAttempts: Int {
        guard let template = teamRoutineTemplate else { return 0 }
        
        if selectedRunThruType != .sectionPractice {
            // For predefined run thru types, calculate total attempts
            let relevantSections = template.sections.filter { section in
                section.components.contains { component in
                    selectedRunThruType.includedSkillCategories.contains(component.category)
                }
            }
            return relevantSections.reduce(0) { $0 + $1.components.reduce(0) { $0 + $1.count } }
        } else {
            // For section practice, only count selected sections
            let selectedSections = template.sections.filter { selectedRoutineSections.contains($0.id) }
            return selectedSections.reduce(0) { $0 + $1.components.reduce(0) { $0 + $1.count } }
        }
    }
    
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
                                
                                if !selectedTeam.athletes.isEmpty {
                                    Text("\(selectedTeam.athletes.count) athletes")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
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
                
                // Run Thru Type Selection
                Section("Run Thru Type") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Choose how you want to run the routine:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            ForEach(RunThruType.allCases, id: \.self) { runThruType in
                                RunThruTypeButton(
                                    type: runThruType,
                                    isSelected: selectedRunThruType == runThruType,
                                    action: { 
                                        selectedRunThruType = runThruType
                                        // Reset section selections when changing run thru type
                                        if runThruType != .sectionPractice {
                                            selectedRoutineSections.removeAll()
                                        }
                                    }
                                )
                            }
                        }
                        
                        if selectedRunThruType != .sectionPractice {
                            Text("This will automatically include: \(selectedRunThruType.description)")
                                .font(.caption)
                                .foregroundColor(.blue)
                                .padding(.top, 4)
                        }
                    }
                    .padding(.vertical, 8)
                }
                
                // Routine Section Selection (only for section practice)
                if selectedRunThruType == .sectionPractice, let template = teamRoutineTemplate, !template.sections.isEmpty {
                    Section("Routine Sections") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Select which sections are being practiced:")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 8) {
                                ForEach(template.sections) { section in
                                    RoutineSectionButton(
                                        section: section,
                                        isSelected: selectedRoutineSections.contains(section.id),
                                        action: {
                                            if selectedRoutineSections.contains(section.id) {
                                                selectedRoutineSections.remove(section.id)
                                            } else {
                                                selectedRoutineSections.insert(section.id)
                                            }
                                        }
                                    )
                                }
                            }
                        }
                    }
                }
                
                // Attempt Summary
                if totalAttempts > 0 {
                    Section("Attempt Summary") {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Total Skills to Attempt:")
                                    .font(.headline)
                                Spacer()
                                Text("\(totalAttempts)")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.blue)
                            }
                            
                            if let template = teamRoutineTemplate {
                                let relevantSections = selectedRunThruType == .sectionPractice ? 
                                    template.sections.filter { selectedRoutineSections.contains($0.id) } :
                                    template.sections.filter { section in
                                        section.components.contains { component in
                                            selectedRunThruType.includedSkillCategories.contains(component.category)
                                        }
                                    }
                                
                                ForEach(relevantSections) { section in
                                    let sectionAttempts = section.components.reduce(0) { $0 + $1.count }
                                    HStack {
                                        Text(section.emoji)
                                        Text(section.displayName)
                                        Spacer()
                                        Text("\(sectionAttempts) skills")
                                            .foregroundColor(.secondary)
                                    }
                                    .font(.caption)
                                }
                            }
                        }
                    }
                }
                
                // Deductions Section
                Section("Deductions") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Deductions (\(deductions.count))")
                                .font(.headline)
                            Spacer()
                            Button("Add Deduction") {
                                showingDeductionEditor = true
                            }
                            .foregroundColor(.blue)
                        }
                        
                        if deductions.isEmpty {
                            Text("No deductions added")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .italic()
                        } else {
                            ForEach(deductions) { deduction in
                                DeductionRowView(deduction: deduction)
                            }
                            
                            Divider()
                            
                            HStack {
                                Text("Total Deductions:")
                                    .font(.headline)
                                Spacer()
                                Text("\(String(format: "%.2f", totalDeductionAmount))")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(.red)
                            }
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
            .sheet(isPresented: $showingDeductionEditor) {
                DeductionEditorView(
                    team: selectedTeam,
                    deductions: $deductions
                )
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
            .onChange(of: selectedTeam) { _ in
                // Reset selections when team changes
                selectedRoutineSections.removeAll()
                deductions.removeAll()
            }
            .refreshable {
                await refreshData()
            }
        }
    }
    
    // Computed property for total deduction amount
    private var totalDeductionAmount: Double {
        return deductions.reduce(0) { $0 + $1.amount }
    }
    
    private func logAttempt() {
        guard let team = selectedTeam else { return }
        
        isSaving = true
        
        // Create the attempt
        let attempt = Attempt(
            teamId: team.id,
            type: .stunt, // Default to stunt for now
            runThruType: selectedRunThruType,
            routineSections: Array(selectedRoutineSections),
            skillCategories: availableSkillCategories,
            deductions: deductions,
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
        notes = ""
        selectedRunThruType = .fullOut
        selectedRoutineSections.removeAll()
        deductions.removeAll()
    }
    
    private func refreshData() async {
        // Data service automatically refreshes, but we can trigger a manual refresh if needed
        print("Refreshing data...")
    }
}

// MARK: - Run Thru Type Button
struct RunThruTypeButton: View {
    let type: RunThruType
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
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(isSelected ? Color.blue.opacity(0.2) : Color.gray.opacity(0.1))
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

// MARK: - Routine Section Button
struct RoutineSectionButton: View {
    let section: RoutineSection
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(section.emoji)
                    .font(.title2)
                
                Text(section.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(isSelected ? Color.blue.opacity(0.2) : Color.gray.opacity(0.1))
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

// MARK: - Deduction Row View
struct DeductionRowView: View {
    let deduction: DeductionEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(deduction.type.emoji)
                Text(deduction.type.displayName)
                Spacer()
                Text("\(String(format: "%.2f", deduction.amount))")
                    .fontWeight(.semibold)
                    .foregroundColor(.red)
            }
            
            if !deduction.athletes.isEmpty {
                HStack {
                    Text("Athletes:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    ForEach(deduction.athletes, id: \.self) { athleteId in
                        // TODO: Get athlete name from data service
                        Text("Athlete \(athleteId)")
                            .font(.caption)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.2))
                            .cornerRadius(4)
                    }
                }
            }
            
            if let notes = deduction.notes {
                Text(notes)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .italic()
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Deduction Editor View
struct DeductionEditorView: View {
    let team: Team?
    @Binding var deductions: [DeductionEntry]
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedType: DeductionType = .buildingBobble
    @State private var customAmount: Double = 0.25
    @State private var selectedAthletes: Set<UUID> = []
    @State private var notes: String = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Deduction Type") {
                    Picker("Type", selection: $selectedType) {
                        ForEach(DeductionType.allCases, id: \.self) { type in
                            HStack {
                                Text(type.emoji)
                                Text(type.displayName)
                                Spacer()
                                Text("\(String(format: "%.2f", type.defaultValue))")
                                    .foregroundColor(.secondary)
                            }
                            .tag(type)
                        }
                    }
                    .pickerStyle(.wheel)
                }
                
                Section("Amount") {
                    HStack {
                        Text("Default: \(String(format: "%.2f", selectedType.defaultValue))")
                        Spacer()
                        TextField("Custom Amount", value: $customAmount, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
                
                if let team = team, !team.athletes.isEmpty {
                    Section("Athletes Involved (Optional)") {
                        ForEach(team.athletes) { athlete in
                            HStack {
                                HStack {
                                    Text(athlete.position.emoji)
                                    Text(athlete.name)
                                    if let number = athlete.number {
                                        Text("#\(number)")
                                            .foregroundColor(.secondary)
                                    }
                                }
                                
                                Spacer()
                                
                                if selectedAthletes.contains(athlete.id) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.blue)
                                } else {
                                    Image(systemName: "circle")
                                        .foregroundColor(.gray)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if selectedAthletes.contains(athlete.id) {
                                    selectedAthletes.remove(athlete.id)
                                } else {
                                    selectedAthletes.insert(athlete.id)
                                }
                            }
                        }
                    }
                }
                
                Section("Notes (Optional)") {
                    TextField("Additional details...", text: $notes, axis: .vertical)
                        .lineLimit(2...4)
                }
            }
            .navigationTitle("Add Deduction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        addDeduction()
                    }
                }
            }
            .onChange(of: selectedType) { newType in
                customAmount = newType.defaultValue
            }
        }
    }
    
    private func addDeduction() {
        let deduction = DeductionEntry(
            type: selectedType,
            amount: customAmount,
            athletes: Array(selectedAthletes),
            notes: notes.isEmpty ? nil : notes
        )
        
        deductions.append(deduction)
        dismiss()
    }
}

// MARK: - Team Picker View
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
                            
                            if !team.athletes.isEmpty {
                                Text("\(team.athletes.count) athletes")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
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
