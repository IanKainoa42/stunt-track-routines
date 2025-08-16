import SwiftUI

struct SettingsView: View {
    @AppStorage("autoSave") private var autoSave = true
    @AppStorage("showNotifications") private var showNotifications = true
    @AppStorage("defaultDeduction") private var defaultDeduction = 0.5
    @AppStorage("themeColor") private var themeColor = "green"
    
    @State private var showingDataExport = false
    @State private var showingDataImport = false
    @State private var showingResetAlert = false
    @State private var showingAbout = false
    
    private let themeColors = [
        ("green", "Green", Color.green),
        ("blue", "Blue", Color.blue),
        ("purple", "Purple", Color.purple),
        ("orange", "Orange", Color.orange),
        ("red", "Red", Color(red: 0.8, green: 0.2, blue: 0.2)) // Custom red
    ]
    
    var body: some View {
        NavigationView {
            Form {
                // General Settings
                Section("General") {
                    Toggle("Auto-save attempts", isOn: $autoSave)
                    Toggle("Show notifications", isOn: $showNotifications)
                    
                    HStack {
                        Text("Default deduction")
                        Spacer()
                        Text("\(defaultDeduction, specifier: "%.2f")")
                            .foregroundColor(.secondary)
                    }
                    
                    Slider(value: $defaultDeduction, in: 0...2, step: 0.1)
                }
                
                // Theme Settings
                Section("Appearance") {
                    HStack {
                        Text("Theme Color")
                        Spacer()
                        ForEach(themeColors, id: \.0) { colorKey, colorName, color in
                            Button(action: {
                                themeColor = colorKey
                            }) {
                                Circle()
                                    .fill(color)
                                    .frame(width: 24, height: 24)
                                    .overlay(
                                        Circle()
                                            .stroke(themeColor == colorKey ? Color.primary : Color.clear, lineWidth: 2)
                                    )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
                
                // Data Management
                Section("Data Management") {
                    Button("Export Data") {
                        showingDataExport = true
                    }
                    .foregroundColor(.blue)
                    
                    Button("Import Data") {
                        showingDataImport = true
                    }
                    .foregroundColor(.blue)
                    
                    Button("Reset All Data") {
                        showingResetAlert = true
                    }
                    .foregroundColor(Color(red: 0.8, green: 0.2, blue: 0.2)) // Custom red
                }
                
                // About
                Section("About") {
                    Button("App Version") {
                        showingAbout = true
                    }
                    .foregroundColor(.secondary)
                    
                    HStack {
                        Text("Build")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showingDataExport) {
                DataExportView()
            }
            .sheet(isPresented: $showingDataImport) {
                DataImportView()
            }
            .alert("Reset All Data", isPresented: $showingResetAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Reset", role: .destructive) {
                    resetAllData()
                }
            } message: {
                Text("This will permanently delete all teams, attempts, and settings. This action cannot be undone.")
            }
            .sheet(isPresented: $showingAbout) {
                AboutView()
            }
        }
    }
    
    private func resetAllData() {
        // TODO: Implement data reset
        print("Resetting all data...")
    }
}

struct DataExportView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var exportFormat = "json"
    @State private var isExporting = false
    
    private let exportFormats = [
        ("json", "JSON"),
        ("csv", "CSV"),
        ("pdf", "PDF")
    ]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Export Format") {
                    Picker("Format", selection: $exportFormat) {
                        ForEach(exportFormats, id: \.0) { format in
                            Text(format.1).tag(format.0)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                
                Section("Data to Export") {
                    Toggle("Teams", isOn: .constant(true))
                    Toggle("Attempts", isOn: .constant(true))
                    Toggle("Routine Templates", isOn: .constant(true))
                    Toggle("Run Records", isOn: .constant(true))
                }
                
                Section {
                    Button(action: exportData) {
                        HStack {
                            Spacer()
                            if isExporting {
                                ProgressView()
                                    .scaleEffect(0.8)
                                Text("Exporting...")
                            } else {
                                Text("Export Data")
                            }
                            Spacer()
                        }
                    }
                    .disabled(isExporting)
                }
            }
            .navigationTitle("Export Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func exportData() {
        isExporting = true
        
        // Simulate export process
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isExporting = false
            // TODO: Implement actual export
            print("Exporting data as \(exportFormat)...")
        }
    }
}

struct DataImportView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedFile: String?
    @State private var isImporting = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Select File") {
                    if let selectedFile = selectedFile {
                        Text(selectedFile)
                            .foregroundColor(.blue)
                    } else {
                        Button("Choose File") {
                            // TODO: Implement file picker
                            selectedFile = "sample_data.json"
                        }
                        .foregroundColor(.blue)
                    }
                }
                
                if selectedFile != nil {
                    Section("Import Options") {
                        Toggle("Overwrite existing data", isOn: .constant(false))
                        Toggle("Merge with existing data", isOn: .constant(true))
                    }
                    
                    Section {
                        Button(action: importData) {
                            HStack {
                                Spacer()
                                if isImporting {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                    Text("Importing...")
                                } else {
                                    Text("Import Data")
                                }
                                Spacer()
                            }
                        }
                        .disabled(isImporting)
                    }
                }
            }
            .navigationTitle("Import Data")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func importData() {
        guard selectedFile != nil else { return }
        
        isImporting = true
        
        // Simulate import process
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isImporting = false
            // TODO: Implement actual import
            print("Importing data from \(selectedFile!)...")
        }
    }
}

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "figure.cheerleading")
                    .font(.system(size: 80))
                    .foregroundColor(.green)
                
                Text("StuntTrack")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Cheerleading routine and attempt tracking app")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                VStack(spacing: 8) {
                    Text("Version 1.0.0")
                    Text("Build 1")
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Text("© 2024 CheerForce")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
