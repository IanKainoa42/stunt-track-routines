import SwiftUI

struct SectionDetailView: View {
    let templateId: UUID
    let sectionId: UUID
    @EnvironmentObject private var dataService: DataService
    @Environment(\.dismiss) private var dismiss
    
    @State private var draftSection: RoutineSection?
    @State private var currentTemplate: RoutineTemplate?
    @State private var sectionName: String = ""
    @State private var isSaving = false
    @State private var errorMessage = ""
    @State private var showingErrorAlert = false
    
    var body: some View {
        Group {
            if let draftSection = draftSection {
                Form {
                    Section("Section Information") {
                        TextField("Section Name", text: $sectionName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    Section("Components") {
                        ForEach(draftSection.components) { component in
                            NavigationLink(value: component.id) {
                                ComponentRow(component: component)
                            }
                        }
                    }
                }
                .navigationTitle(draftSection.name.isEmpty ? "Section" : draftSection.name)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Save") {
                            saveSection()
                        }
                        .disabled(isSaving)
                    }
                }
                .navigationDestination(for: UUID.self) { componentId in
                    ComponentDetailView(
                        templateId: templateId,
                        sectionId: sectionId,
                        componentId: componentId
                    )
                    .environmentObject(dataService)
                }
            } else {
                ProgressView("Loading section...")
                    .navigationTitle("Section")
            }
        }
        .onAppear {
            loadSection()
        }
        .alert("Error", isPresented: $showingErrorAlert) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private func loadSection() {
        Task {
            do {
                // Load current template
                let template = try await dataService.fetchRoutineTemplateById(templateId)
                await MainActor.run {
                    currentTemplate = template
                }
                
                // Find the section by ID
                if let template = template,
                   let section = template.sections.first(where: { $0.id == sectionId }) {
                    await MainActor.run {
                        // Create a mutable copy of the section
                        draftSection = RoutineSection(
                            id: section.id,
                            name: section.name,
                            order: section.order,
                            components: section.components
                        )
                        sectionName = section.name
                    }
                } else {
                    await MainActor.run {
                        errorMessage = "Section not found"
                        showingErrorAlert = true
                    }
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to load section: \(error.localizedDescription)"
                    showingErrorAlert = true
                }
            }
        }
    }
    
    private func saveSection() {
        guard let draftSection = draftSection else { return }
        
        isSaving = true
        
        Task {
            do {
                // Load fresh template
                guard let currentTemplate = try await dataService.fetchRoutineTemplateById(templateId) else {
                    throw NSError(domain: "SectionDetailView", code: 404, userInfo: [NSLocalizedDescriptionKey: "Template not found"])
                }
                
                // Create updated template with modified section
                var updatedTemplate = currentTemplate
                if let sectionIndex = updatedTemplate.sections.firstIndex(where: { $0.id == sectionId }) {
                    // Create updated section with new name
                    let updatedSection = RoutineSection(
                        id: draftSection.id,
                        name: sectionName,
                        order: draftSection.order,
                        components: draftSection.components
                    )
                    updatedTemplate.sections[sectionIndex] = updatedSection
                    updatedTemplate.updatedAt = Date()
                    
                    // Save updated template
                    try await dataService.upsertRoutineTemplate(updatedTemplate)
                    
                    await MainActor.run {
                        isSaving = false
                        dismiss()
                    }
                } else {
                    throw NSError(domain: "SectionDetailView", code: 404, userInfo: [NSLocalizedDescriptionKey: "Section not found in template"])
                }
            } catch {
                await MainActor.run {
                    isSaving = false
                    errorMessage = "Failed to save section: \(error.localizedDescription)"
                    showingErrorAlert = true
                }
            }
        }
    }
}

struct ComponentRow: View {
    let component: RoutineComponent
    
    var body: some View {
        HStack {
            Text(component.category.emoji)
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(component.category.displayName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text("\(component.count) skills")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationView {
        SectionDetailView(templateId: UUID(), sectionId: UUID())
            .environmentObject(DataService.shared)
    }
}
