import SwiftUI

struct ComponentDetailView: View {
    let templateId: UUID
    let sectionId: UUID
    let componentId: UUID
    @EnvironmentObject private var dataService: DataService
    @Environment(\.dismiss) private var dismiss
    
    @State private var draftComponent: RoutineComponent?
    @State private var currentTemplate: RoutineTemplate?
    @State private var isSaving = false
    @State private var errorMessage = ""
    @State private var showingErrorAlert = false
    @State private var showingAddSkill = false
    
    var body: some View {
        Group {
            if let draftComponent = draftComponent {
                Form {
                    componentInformationSection
                    skillsSection
                }
                .navigationTitle(draftComponent.category.displayName)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Save") {
                            saveComponent()
                        }
                        .disabled(isSaving)
                    }
                }
                .sheet(isPresented: $showingAddSkill) {
                    AddSkillView { skillName, reps in
                        addSkill(name: skillName, reps: reps)
                    }
                }
            } else {
                ProgressView("Loading component...")
                    .navigationTitle("Component")
            }
        }
        .onAppear {
            loadComponent()
        }
        .alert("Error", isPresented: $showingErrorAlert) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - View Components
    private var componentInformationSection: some View {
        Section("Component Information") {
            HStack {
                Text(draftComponent?.category.emoji ?? "")
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(draftComponent?.category.displayName ?? "")
                        .font(.headline)
                    
                    Text("Quick count for this section")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if let draftComponent = draftComponent {
                    Stepper("\(draftComponent.count)", value: Binding(
                        get: { draftComponent.count },
                        set: { newCount in
                            if let index = currentTemplate?.sections.firstIndex(where: { $0.id == sectionId }),
                               let componentIndex = currentTemplate?.sections[index].components.firstIndex(where: { $0.id == componentId }) {
                                self.draftComponent = RoutineComponent(
                                    id: draftComponent.id,
                                    category: draftComponent.category,
                                    count: newCount,
                                    skills: draftComponent.skills
                                )
                            }
                        }
                    ), in: 0...99)
                }
            }
        }
    }
    
    private var skillsSection: some View {
        Section("Skills") {
            if let draftComponent = draftComponent, draftComponent.skills.isEmpty {
                Text("No skills added yet")
                    .foregroundColor(.secondary)
                    .italic()
            } else if let draftComponent = draftComponent {
                ForEach(draftComponent.skills) { skill in
                    SkillRow(skill: skill)
                }
                .onDelete(perform: deleteSkill)
            }
            
            Button("Add Skill") {
                showingAddSkill = true
            }
            .foregroundColor(.blue)
        }
    }
    
    private func loadComponent() {
        Task {
            do {
                // Load current template
                let template = try await dataService.fetchRoutineTemplateById(templateId)
                await MainActor.run {
                    currentTemplate = template
                }
                
                // Find the section and component by ID
                if let template = template,
                   let section = template.sections.first(where: { $0.id == sectionId }),
                   let component = section.components.first(where: { $0.id == componentId }) {
                    await MainActor.run {
                        // Create a mutable copy of the component
                        draftComponent = RoutineComponent(
                            id: component.id,
                            category: component.category,
                            count: component.count,
                            skills: component.skills
                        )
                    }
                } else {
                    await MainActor.run {
                        errorMessage = "Component not found"
                        showingErrorAlert = true
                    }
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to load component: \(error.localizedDescription)"
                    showingErrorAlert = true
                }
            }
        }
    }
    
    private func addSkill(name: String, reps: Int) {
        guard var draftComponent = draftComponent else { return }
        
        let newSkill = SkillItem(name: name, reps: reps)
        draftComponent.skills.append(newSkill)
        
        // Update count to match skills
        draftComponent.count = draftComponent.skills.reduce(0) { $0 + $1.reps }
        
        self.draftComponent = draftComponent
    }
    
    private func deleteSkill(offsets: IndexSet) {
        guard var draftComponent = draftComponent else { return }
        
        draftComponent.skills.remove(atOffsets: offsets)
        
        // Update count to match skills
        draftComponent.count = draftComponent.skills.reduce(0) { $0 + $1.reps }
        
        self.draftComponent = draftComponent
    }
    
    private func saveComponent() {
        guard let draftComponent = draftComponent else { return }
        
        isSaving = true
        
        Task {
            do {
                // Load fresh template
                guard let currentTemplate = try await dataService.fetchRoutineTemplateById(templateId) else {
                    throw NSError(domain: "ComponentDetailView", code: 404, userInfo: [NSLocalizedDescriptionKey: "Template not found"])
                }
                
                // Create updated template with modified component
                var updatedTemplate = currentTemplate
                if let sectionIndex = updatedTemplate.sections.firstIndex(where: { $0.id == sectionId }),
                   let componentIndex = updatedTemplate.sections[sectionIndex].components.firstIndex(where: { $0.id == componentId }) {
                    
                    updatedTemplate.sections[sectionIndex].components[componentIndex] = draftComponent
                    updatedTemplate.updatedAt = Date()
                    
                    // Save updated template
                    try await dataService.upsertRoutineTemplate(updatedTemplate)
                    
                    await MainActor.run {
                        isSaving = false
                        dismiss()
                    }
                } else {
                    throw NSError(domain: "ComponentDetailView", code: 404, userInfo: [NSLocalizedDescriptionKey: "Component not found in template"])
                }
            } catch {
                await MainActor.run {
                    isSaving = false
                    errorMessage = "Failed to save component: \(error.localizedDescription)"
                    showingErrorAlert = true
                }
            }
        }
    }
}

struct SkillRow: View {
    let skill: SkillItem
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(skill.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                if !skill.tags.isEmpty {
                    Text(skill.tags.joined(separator: ", "))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Text("×\(skill.reps)")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.blue)
        }
        .padding(.vertical, 2)
    }
}

struct AddSkillView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var skillName = ""
    @State private var reps = 1
    @State private var selectedPreset: String?
    
    let onSave: (String, Int) -> Void
    
    private let skillPresets: [ComponentCategory: [String]] = [
        .tumblingRunning: ["RO-BHS-Tuck", "RO-BHS-Full", "RO-Tuck", "RO-Layout", "RO-BHS-Layout"],
        .tumblingStanding: ["BHS", "BHS-BHS", "Standing Tuck", "Toe-BHS", "Standing Full"],
        .jumps: ["Toe Touch", "Pike", "Hurdler", "Double", "Triple", "Split"],
        .stunts: ["Lib", "Stretch", "Tick-Tock", "1½ Up", "Full-Up", "Rewind", "Heel Stretch"],
        .tosses: ["Toe Touch", "Pike", "Kick Full", "Kick Double", "Kick Triple"],
        .pyramid: ["Sequence A", "Sequence B", "Sequence C", "Inversion"],
        .dance: ["8-count", "16-count", "32-count", "Choreography"]
    ]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Skill Information") {
                    TextField("Skill Name", text: $skillName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    Stepper("Repetitions: \(reps)", value: $reps, in: 1...10)
                }
                
                if let category = getCategoryFromContext() {
                    Section("Common \(category.displayName) Skills") {
                        ForEach(skillPresets[category] ?? [], id: \.self) { preset in
                            Button(preset) {
                                skillName = preset
                                selectedPreset = preset
                            }
                            .foregroundColor(selectedPreset == preset ? .blue : .primary)
                        }
                    }
                }
            }
            .navigationTitle("Add Skill")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        let name = skillName.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !name.isEmpty {
                            onSave(name, reps)
                            dismiss()
                        }
                    }
                    .disabled(skillName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
    
    private func getCategoryFromContext() -> ComponentCategory? {
        // This would need to be passed from the parent view
        // For now, we'll show all presets
        return nil
    }
}

#Preview {
    NavigationView {
        ComponentDetailView(templateId: UUID(), sectionId: UUID(), componentId: UUID())
            .environmentObject(DataService.shared)
    }
}
