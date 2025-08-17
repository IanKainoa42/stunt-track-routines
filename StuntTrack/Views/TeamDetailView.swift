import SwiftUI

struct TeamDetailView: View {
    let team: Team
    @State private var attempts: [Attempt] = []
    @State private var showingRoutineEditor = false
    @State private var routineTemplate: RoutineTemplate?
    @EnvironmentObject private var dataService: DataService
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Team Header
                VStack(spacing: 8) {
                    Text(team.name)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                    
                    Text("Team ID: \(team.id)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                
                // Stats Grid
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    StatCard(title: "Hit Rate", value: team.formattedHitRate, color: .green, icon: "target")
                    StatCard(title: "Total Deductions", value: team.formattedDeductions, color: .red, icon: "minus.circle")
                    StatCard(title: "Attempts", value: team.formattedAttempts, color: .blue, icon: "number.circle")
                    StatCard(title: "Deductions/Attempt", value: team.formattedDeductionsPerAttempt, color: .orange, icon: "chart.bar")
                }
                .padding(.horizontal)
                
                // Routine Management
                VStack(alignment: .leading, spacing: 12) {
                    Text("Routine Management")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    HStack {
                        Button(action: { showingRoutineEditor = true }) {
                            HStack {
                                Image(systemName: "figure.cheerleading")
                                Text("Edit Routine")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                        
                        if let template = routineTemplate {
                            Button(action: { 
                                // TODO: Clone routine functionality
                            }) {
                                HStack {
                                    Image(systemName: "doc.on.doc")
                                    Text("Clone")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.green)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Recent Attempts
                VStack(alignment: .leading, spacing: 12) {
                    Text("Recent Attempts")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    if attempts.isEmpty {
                        Text("No attempts recorded yet")
                            .foregroundColor(.secondary)
                            .padding()
                    } else {
                        LazyVStack(spacing: 8) {
                            ForEach(attempts.prefix(10)) { attempt in
                                AttemptRowView(attempt: attempt)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                Spacer(minLength: 100)
            }
        }
        .navigationTitle("Team Details")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadTeamAttempts()
            loadRoutineTemplate()
        }
        .sheet(isPresented: $showingRoutineEditor) {
            RoutineEditorView(team: team, template: routineTemplate)
                .environmentObject(dataService)
        }
    }
    
    private func loadTeamAttempts() {
        // TODO: Load attempts for this team from data source
        // For now, filter sample data
        attempts = Attempt.sampleData.filter { $0.teamId == team.id }
    }
    
    private func loadRoutineTemplate() {
        Task {
            do {
                let templates = try await dataService.fetchRoutineTemplates(for: team.id)
                await MainActor.run {
                    routineTemplate = templates.first
                }
            } catch {
                print("Failed to load routine template: \(error)")
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    let icon: String
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct AttemptRowView: View {
    let attempt: Attempt
    
    var body: some View {
        HStack {
            Text(attempt.type.emoji)
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(attempt.type.displayName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(attempt.timestamp, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            if let deduction = attempt.deduction {
                Text("-\(deduction, specifier: "%.2f")")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.red)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

#Preview {
    NavigationView {
        TeamDetailView(team: Team.sampleData[0])
    }
}
