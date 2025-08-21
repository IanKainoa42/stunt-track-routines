import SwiftUI

struct RoutinesView: View {
    @EnvironmentObject private var dataService: DataService
    @State private var searchText = ""
    @State private var selectedTeamFilter: String? = nil
    @State private var showingCreateRoutine = false
    @State private var selectedTeam: Team?
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""
    @State private var showingRoutineEditor = false
    @State private var routineToEdit: RoutineTemplate?
    
    var filteredRoutines: [RoutineTemplate] {
        var routines = dataService.routineTemplates
        
        // Filter by team if selected
        if let teamFilter = selectedTeamFilter {
            routines = routines.filter { $0.teamId == teamFilter }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            routines = routines.filter { routine in
                let teamName = dataService.teams.first(where: { $0.id == routine.teamId })?.name ?? "Unknown Team"
                return teamName.localizedCaseInsensitiveContains(searchText) ||
                routine.sections.contains { section in
                    section.name.localizedCaseInsensitiveContains(searchText)
                }
            }
        }
        
        return routines
    }
    
    private var teamFilterSection: some View {
        Group {
            if !dataService.teams.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        Button(action: { selectedTeamFilter = nil }) {
                            Text("All Teams")
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(selectedTeamFilter == nil ? Color.blue : Color(.systemGray5))
                                .foregroundColor(selectedTeamFilter == nil ? .white : .primary)
                                .cornerRadius(20)
                        }
                        
                        ForEach(dataService.teams) { team in
                            Button(action: { selectedTeamFilter = team.id }) {
                                Text(team.name)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(selectedTeamFilter == team.id ? Color.blue : Color(.systemGray5))
                                    .foregroundColor(selectedTeamFilter == team.id ? .white : .primary)
                                    .cornerRadius(20)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 8)
                .background(Color(.systemGray6))
            }
        }
    }
    
    private var routinesListSection: some View {
        Group {
            if filteredRoutines.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "figure.cheerleading")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    
                    Text(searchText.isEmpty && selectedTeamFilter == nil ? "No routines yet" : "No matching routines")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    if searchText.isEmpty && selectedTeamFilter == nil {
                        Text("Create your first routine template to get started")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        Button(action: { showingCreateRoutine = true }) {
                            Label("Create Routine", systemImage: "plus.circle.fill")
                                .font(.headline)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(filteredRoutines) { routine in
                        RoutineCardView(
                            routine: routine,
                            onEdit: { editRoutine(routine) },
                            onClone: { cloneRoutine(routine) },
                            onDelete: { deleteRoutine(routine) }
                        )
                    }
                }
                .listStyle(PlainListStyle())
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                teamFilterSection
                routinesListSection
            }
            .navigationTitle("Routines")
            .searchable(text: $searchText, prompt: "Search routines")
            .refreshable {
                await refreshRoutines()
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingCreateRoutine = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateRoutine) {
                CreateRoutineView()
            }
            .sheet(isPresented: $showingRoutineEditor) {
                if let routine = routineToEdit,
                   let team = dataService.teams.first(where: { $0.id == routine.teamId }) {
                    RoutineEditorView(team: team, template: routine)
                        .environmentObject(dataService)
                }
            }
            .alert("Error", isPresented: $showingErrorAlert) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private func editRoutine(_ routine: RoutineTemplate) {
        routineToEdit = routine
        showingRoutineEditor = true
    }
    
    private func cloneRoutine(_ routine: RoutineTemplate) {
        // TODO: Show team selection for cloning
        let teamName = dataService.teams.first(where: { $0.id == routine.teamId })?.name ?? "Unknown Team"
        print("Clone routine: \(teamName)")
    }
    
    private func deleteRoutine(_ routine: RoutineTemplate) {
        Task {
            do {
                try await dataService.deleteRoutineTemplate(routine.id)
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to delete routine: \(error.localizedDescription)"
                    showingErrorAlert = true
                }
            }
        }
    }
    
    private func refreshRoutines() async {
        // Data service automatically refreshes, but we can trigger a manual refresh if needed
        print("Refreshing routines...")
    }
}

struct RoutineCardView: View {
    let routine: RoutineTemplate
    let onEdit: () -> Void
    let onClone: () -> Void
    let onDelete: () -> Void
    
    @EnvironmentObject private var dataService: DataService
    @State private var showingActionSheet = false
    
    private var teamName: String {
        dataService.teams.first(where: { $0.id == routine.teamId })?.name ?? "Unknown Team"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(teamName)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("\(routine.sections.count) sections")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: { showingActionSheet = true }) {
                    Image(systemName: "ellipsis.circle")
                        .foregroundColor(.secondary)
                }
            }
            
            if !routine.sections.isEmpty {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 8) {
                    ForEach(routine.sections.prefix(4)) { section in
                        SectionChipView(section: section)
                    }
                    
                    if routine.sections.count > 4 {
                        Text("+\(routine.sections.count - 4) more")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 4)
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                    }
                }
            } else {
                Text("No sections defined")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .italic()
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .actionSheet(isPresented: $showingActionSheet) {
            ActionSheet(
                title: Text("Routine Actions"),
                buttons: [
                    .default(Text("Edit")) { onEdit() },
                    .default(Text("Clone")) { onClone() },
                    .destructive(Text("Delete")) { onDelete() },
                    .cancel()
                ]
            )
        }
    }
}

struct SectionChipView: View {
    let section: RoutineSection
    
    var body: some View {
        VStack(spacing: 2) {
            Text(section.name)
                .font(.caption)
                .fontWeight(.medium)
                .lineLimit(1)
            
            Text("\(section.components.count) components")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .background(Color(.systemBackground))
        .cornerRadius(6)
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(Color.blue.opacity(0.3), lineWidth: 1)
        )
    }
}

struct CreateRoutineView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var dataService: DataService
    @State private var selectedTeam: Team?
    @State private var showingTeamPicker = false
    @State private var isCreating = false
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Team Selection") {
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
                
                Section {
                    Button("Create Routine") {
                        createRoutine()
                    }
                    .disabled(selectedTeam == nil || isCreating)
                }
            }
            .navigationTitle("Create Routine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingTeamPicker) {
                TeamPickerView(teams: dataService.teams, selectedTeam: $selectedTeam)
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
        }
    }
    
    private func createRoutine() {
        guard let team = selectedTeam else { return }
        
        isCreating = true
        
        let newRoutine = RoutineTemplate(
            teamId: team.id,
            sections: []
        )
        
        Task {
            do {
                try await dataService.saveRoutineTemplate(newRoutine)
                await MainActor.run {
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to create routine: \(error.localizedDescription)"
                    showingErrorAlert = true
                    isCreating = false
                }
            }
        }
    }
}

#Preview {
    RoutinesView()
        .environmentObject(MockDataService())
}
