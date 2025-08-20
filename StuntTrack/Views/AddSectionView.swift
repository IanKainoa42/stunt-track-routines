import SwiftUI

struct AddSectionView: View {
    let onAdd: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var sectionName = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Section Information") {
                    TextField("Section Name", text: $sectionName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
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
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add Section") {
                        if !sectionName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            onAdd(sectionName.trimmingCharacters(in: .whitespacesAndNewlines))
                            dismiss()
                        }
                    }
                    .disabled(sectionName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

#Preview {
    AddSectionView { sectionName in
        print("Adding section: \(sectionName)")
    }
}
