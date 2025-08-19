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
                
                // Roster Section
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Roster")
                            .font(.headline)
                        Spacer()
                        NavigationLink(destination: TeamRosterView(team: team)) {
                            Text("View All")
                                .font(.caption)
                                .foregroundColor(.blue)
                        }
                    }
                    .padding(.horizontal)
                    
                    if team.athletes.isEmpty {
                        Text("No athletes added yet")
                            .foregroundColor(.secondary)
                            .padding()
                    } else {
                        LazyVStack(spacing: 8) {
                            ForEach(team.athletes.prefix(5)) { athlete in
                                AthleteRowView(athlete: athlete)
                            }
                            
                            if team.athletes.count > 5 {
                                HStack {
                                    Spacer()
                                    Text("+ \(team.athletes.count - 5) more athletes")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Spacer()
                                }
                                .padding(.vertical, 8)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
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
                
                // Run Thru Statistics
                VStack(alignment: .leading, spacing: 12) {
                    Text("Run Thru Performance")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    let runThruStats = dataService.getRunThruStats(for: team.id)
                    if runThruStats.isEmpty {
                        Text("No run thru data available")
                            .foregroundColor(.secondary)
                            .padding()
                    } else {
                        LazyVStack(spacing: 8) {
                            ForEach(Array(runThruStats.keys.sorted { runThruStats[$0]?.totalAttempts ?? 0 > runThruStats[$1]?.totalAttempts ?? 0 }), id: \.self) { runThruType in
                                if let stats = runThruStats[runThruType] {
                                    RunThruStatsRowView(runThruType: runThruType, stats: stats)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                // Routine Section Performance
                VStack(alignment: .leading, spacing: 12) {
                    Text("Routine Section Performance")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    let sectionStats = dataService.getRoutineSectionStats(for: team.id)
                    if sectionStats.isEmpty {
                        Text("No routine section data available")
                            .foregroundColor(.secondary)
                            .padding()
                    } else {
                        LazyVStack(spacing: 8) {
                            ForEach(Array(sectionStats.values.sorted { $0.totalAttempts > $1.totalAttempts }), id: \.sectionId) { stats in
                                RoutineSectionStatsRowView(stats: stats)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                
                // Skill Category Performance
                VStack(alignment: .leading, spacing: 12) {
                    Text("Skill Category Performance")
                        .font(.headline)
                        .padding(.horizontal)
                    
                    let skillStats = dataService.getSkillCategoryStats(for: team.id)
                    if skillStats.isEmpty {
                        Text("No skill category data available")
                            .foregroundColor(.secondary)
                            .padding()
                    } else {
                        LazyVStack(spacing: 8) {
                            ForEach(Array(skillStats.values.sorted { $0.totalAttempts > $1.totalAttempts }), id: \.category) { stats in
                                SkillCategoryStatsRowView(stats: stats)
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
        .background(Color.gray.opacity(0.1))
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
                
                HStack(spacing: 4) {
                    Text(attempt.runThruType.emoji)
                        .font(.caption)
                    
                    Text(attempt.runThruType.displayName)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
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
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}

#Preview {
    NavigationView {
        TeamDetailView(team: Team.sampleData[0])
    }
}

// MARK: - Run Thru Stats Row View
struct RunThruStatsRowView: View {
    let runThruType: RunThruType
    let stats: RunThruStats
    
    var body: some View {
        HStack {
            HStack(spacing: 8) {
                Text(runThruType.emoji)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(runThruType.displayName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text(runThruType.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(stats.formattedHitRate)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
                
                Text("\(stats.totalAttempts) attempts")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}

// MARK: - Routine Section Stats Row View
struct RoutineSectionStatsRowView: View {
    let stats: RoutineSectionStats
    
    var body: some View {
        HStack {
            HStack(spacing: 8) {
                Text("📝")
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Section \(stats.sectionId.uuidString.prefix(8))")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text("Routine section performance")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(stats.formattedHitRate)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
                
                Text("\(stats.totalAttempts) attempts")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}

// MARK: - Skill Category Stats Row View
struct SkillCategoryStatsRowView: View {
    let stats: SkillCategoryStats
    
    var body: some View {
        HStack {
            HStack(spacing: 8) {
                Text(stats.category.emoji)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(stats.category.displayName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    Text("Skill category performance")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(stats.formattedHitRate)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
                
                Text("\(stats.totalAttempts) attempts")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(8)
    }
}
