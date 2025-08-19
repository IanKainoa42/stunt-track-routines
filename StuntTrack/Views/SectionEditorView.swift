import SwiftUI

struct SectionEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var section: RoutineSection
    
    let onSave: (RoutineSection) -> Void
    
    init(section: RoutineSection, onSave: @escaping (RoutineSection) -> Void) {
        self._section = State(initialValue: section)
        self.onSave = onSave
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Section Details")) {
                    TextField("Section Name", text: $section.name)
                    
                    Stepper("Order: \(section.order)", value: $section.order, in: 1...10)
                }
                
                Section(header: Text("Components")) {
                    ForEach(section.components) { component in
                        ComponentRowView(component: component) { updatedComponent in
                            updateComponent(updatedComponent)
                        }
                    }
                    .onDelete(perform: deleteComponents)
                    
                    Button("Add Component") {
                        addComponent()
                    }
                }
            }
            .navigationTitle("Edit Section")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        onSave(section)
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func updateComponent(_ updatedComponent: SectionComponent) {
        if let index = section.components.firstIndex(where: { $0.id == updatedComponent.id }) {
            section.components[index] = updatedComponent
        }
    }
    
    private func addComponent() {
        let newComponent = SectionComponent(category: .stunts, count: 1)
        section.components.append(newComponent)
    }
    
    private func deleteComponents(offsets: IndexSet) {
        section.components.remove(atOffsets: offsets)
    }
}

struct ComponentRowView: View {
    @State private var component: SectionComponent
    let onUpdate: (SectionComponent) -> Void
    
    init(component: SectionComponent, onUpdate: @escaping (SectionComponent) -> Void) {
        self._component = State(initialValue: component)
        self.onUpdate = onUpdate
    }
    
    var body: some View {
        HStack {
            Picker("Category", selection: $component.category) {
                ForEach(SkillCategory.allCases, id: \.self) { category in
                    Text(category.displayName).tag(category)
                }
            }
            .pickerStyle(MenuPickerStyle())
            .onChange(of: component.category) { oldValue, newValue in
                onUpdate(component)
            }
            
            Spacer()
            
            Stepper("Count: \(component.count)", value: $component.count, in: 1...20)
                .onChange(of: component.count) { oldValue, newValue in
                    onUpdate(component)
                }
        }
    }
}

#Preview {
    SectionEditorView(
        section: RoutineSection(
            name: "Opening",
            order: 1,
            components: [
                SectionComponent(category: .stunts, count: 3),
                SectionComponent(category: .jumps, count: 2)
            ]
        )
    ) { _ in
        // Preview action
    }
}