import SwiftUI
import UIKit

struct RoutineEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var dataService: DataService
    
    let team: Team
    @State private var routineTemplate: RoutineTemplate
    @State private var showingAddSection = false
    @State private var showingAddComponent = false
    @State private var selectedSection: RoutineSection?
    @State private var isSaving = false
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""
    
    init(team: Team, template: RoutineTemplate? = nil) {
        self.team = team
        if let template = template {
            self._routineTemplate = State(initialValue: template)
        } else {
            self._routineTemplate = State(initialValue: RoutineTemplate(
                teamId: UUID(uuidString: team.id) ?? UUID(),
                teamName: team.name,
                sections: []
            ))
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header Info
                VStack(spacing: 8) {
                    Text(team.name)
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("Routine Template")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color(UIColor.systemGray6))
                
                // Sections List
                if routineTemplate.sections.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "figure.cheerleading")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        
                        Text("No sections yet")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Text("Tap the + button to add your first section")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                        
                        Button(action: { showingAddSection = true }) {
                            Label("Add Section", systemImage: "plus.circle.fill")
                                .font(.headline)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(routineTemplate.sections) { section in
                            SectionCardView(
                                section: section,
                                onEdit: { selectedSection = section },
                                onDelete: { deleteSection(section) }
                            )
                        }
                        .onMove(perform: moveSections)
                        .onDelete(perform: deleteSections)
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Routine Editor")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack {
                        Button(action: { showingAddSection = true }) {
                            Image(systemName: "plus")
                        }
                        
                        Button("Save") {
                            saveRoutine()
                        }
                        .disabled(routineTemplate.sections.isEmpty || isSaving)
                    }
                }
            }
            .sheet(isPresented: $showingAddSection) {
                AddSectionView { sectionName in
                    addSection(name: sectionName)
                }
            }
            .sheet(item: $selectedSection) { section in
                SectionEditorView(
                    section: section,
                    onSave: { updatedSection in
                        updateSection(updatedSection)
                    }
                )
            }
            .alert("Error", isPresented: $showingErrorAlert) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private func addSection(name: String) {
        let newSection = RoutineSection(
            name: name,
            order: routineTemplate.sections.count,
            components: []
        )
        routineTemplate.sections.append(newSection)
    }
    
    private func updateSection(_ updatedSection: RoutineSection) {
        if let index = routineTemplate.sections.firstIndex(where: { $0.id == updatedSection.id }) {
            routineTemplate.sections[index] = updatedSection
        }
    }
    
    private func deleteSection(_ section: RoutineSection) {
        routineTemplate.sections.removeAll { $0.id == section.id }
        // Reorder remaining sections
        for (index, section) in routineTemplate.sections.enumerated() {
            routineTemplate.sections[index].order = index
        }
    }
    
    private func deleteSections(offsets: IndexSet) {
        routineTemplate.sections.remove(atOffsets: offsets)
        // Reorder remaining sections
        for (index, section) in routineTemplate.sections.enumerated() {
            routineTemplate.sections[index].order = index
        }
    }
    
    private func moveSections(from source: IndexSet, to destination: Int) {
        routineTemplate.sections.move(fromOffsets: source, toOffset: destination)
        // Update order after move
        for (index, section) in routineTemplate.sections.enumerated() {
            routineTemplate.sections[index].order = index
        }
    }
    
    private func saveRoutine() {
        isSaving = true
        
        Task {
            do {
                try await dataService.saveRoutineTemplate(routineTemplate)
                await MainActor.run {
                    isSaving = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to save routine: \(error.localizedDescription)"
                    showingErrorAlert = true
                    isSaving = false
                }
            }
        }
    }
}

struct SectionCardView: View {
    let section: RoutineSection
    let onEdit: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(section.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("\(section.components.count) components")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                HStack(spacing: 8) {
                    Button(action: onEdit) {
                        Image(systemName: "pencil")
                            .foregroundColor(.blue)
                    }
                    
                    Button(action: onDelete) {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                    }
                }
            }
            
            if !section.components.isEmpty {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 8) {
                    ForEach(section.components) { component in
                        ComponentChipView(component: component)
                    }
                }
            } else {
                Text("No components yet")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .italic()
            }
        }
        .padding()
        .background(Color(UIColor.systemGray6))
        .cornerRadius(12)
    }
}

struct ComponentChipView: View {
    let component: SectionComponent
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: component.category.icon)
                .font(.caption)
                .foregroundColor(Color(component.category.color))
            
            Text(component.category.displayName)
                .font(.caption)
                .fontWeight(.medium)
            
            Text("×\(component.count)")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(UIColor.systemBackground))
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(component.category.color).opacity(0.3), lineWidth: 1)
        )
    }
}

struct AddSectionView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var sectionName = ""
    
    let onSave: (String) -> Void
    
    var body: some View {
        NavigationView {
            Form {
                Section("Section Information") {
                    TextField("Section Name", text: $sectionName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                
                Section {
                    Button("Add Section") {
                        let name = sectionName.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !name.isEmpty {
                            onSave(name)
                            dismiss()
                        }
                    }
                    .disabled(sectionName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .navigationTitle("Add Section")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    RoutineEditorView(team: Team.sampleData[0])
        .environmentObject(MockDataService())
}
