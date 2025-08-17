import Foundation
import Combine
import SwiftUI

// MARK: - Data Service Protocol
protocol DataServiceProtocol {
    func fetchTeams() async throws -> [Team]
    func saveTeam(_ team: Team) async throws
    func deleteTeam(_ teamId: String) async throws
    
    func fetchAttempts(for teamId: String?) async throws -> [Attempt]
    func saveAttempt(_ attempt: Attempt) async throws
    func deleteAttempt(_ attemptId: String) async throws
    
    func fetchRoutineTemplates(for teamId: String?) async throws -> [RoutineTemplate]
    func saveRoutineTemplate(_ template: RoutineTemplate) async throws
    func deleteRoutineTemplate(_ templateId: UUID) async throws
    func cloneRoutineTemplate(_ template: RoutineTemplate, for teamId: UUID, teamName: String) async throws -> RoutineTemplate
    
    func fetchRunRecords(for teamId: String?) async throws -> [RunRecord]
    func saveRunRecord(_ record: RunRecord) async throws
    func deleteRunRecord(_ recordId: UUID) async throws
}

// MARK: - Data Service Implementation
class DataService: DataServiceProtocol, ObservableObject {
    static let shared = DataService()
    
    @Published var teams: [Team] = []
    @Published var attempts: [Attempt] = []
    @Published var routineTemplates: [RoutineTemplate] = []
    @Published var runRecords: [RunRecord] = []
    
    private var cancellables = Set<AnyCancellable>()
    
    private init() {
        // Load initial data
        Task {
            await loadInitialData()
        }
    }
    
    // MARK: - Initial Data Loading
    private func loadInitialData() async {
        await MainActor.run {
            self.teams = Team.sampleData
            self.attempts = Attempt.sampleData
            self.routineTemplates = RoutineTemplate.sampleData
            self.runRecords = RunRecord.sampleData
        }
    }
    
    // MARK: - Team Management
    func fetchTeams() async throws -> [Team] {
        return teams
    }
    
    func saveTeam(_ team: Team) async throws {
        await MainActor.run {
            if let index = self.teams.firstIndex(where: { $0.id == team.id }) {
                self.teams[index] = team
            } else {
                self.teams.append(team)
            }
        }
    }
    
    func deleteTeam(_ teamId: String) async throws {
        await MainActor.run {
            self.teams.removeAll { $0.id == teamId }
            // Also remove attempts for this team
            self.attempts.removeAll { $0.teamId == teamId }
            // Remove routine templates for this team - handle UUID conversion
            self.routineTemplates.removeAll { template in
                if let teamUUID = UUID(uuidString: teamId) {
                    return template.teamId == teamUUID
                }
                return template.teamName == teamId
            }
            // Remove run records for this team
            self.runRecords.removeAll { record in
                if let teamUUID = UUID(uuidString: teamId) {
                    return record.teamId == teamUUID
                }
                return false
            }
        }
    }
    
    // MARK: - Attempt Management
    func fetchAttempts(for teamId: String?) async throws -> [Attempt] {
        if let teamId = teamId {
            return attempts.filter { $0.teamId == teamId }
        }
        return attempts
    }
    
    func saveAttempt(_ attempt: Attempt) async throws {
        await MainActor.run {
            if let index = self.attempts.firstIndex(where: { $0.id == attempt.id }) {
                self.attempts[index] = attempt
            } else {
                self.attempts.insert(attempt, at: 0)
            }
        }
        
        // Update team stats
        await updateTeamStats(for: attempt.teamId)
    }
    
    func deleteAttempt(_ attemptId: String) async throws {
        await MainActor.run {
            self.attempts.removeAll { $0.id == attemptId }
        }
    }
    
    // MARK: - Routine Template Management
    func fetchRoutineTemplates(for teamId: String?) async throws -> [RoutineTemplate] {
        if let teamId = teamId {
            // Try UUID conversion first
            if let teamUUID = UUID(uuidString: teamId) {
                return routineTemplates.filter { $0.teamId == teamUUID }
            } else {
                // Fallback to team name matching
                return routineTemplates.filter { $0.teamName == teamId }
            }
        }
        return routineTemplates
    }
    
    func saveRoutineTemplate(_ template: RoutineTemplate) async throws {
        await MainActor.run {
            if let index = self.routineTemplates.firstIndex(where: { $0.id == template.id }) {
                self.routineTemplates[index] = template
            } else {
                self.routineTemplates.append(template)
            }
        }
    }
    
    func deleteRoutineTemplate(_ templateId: UUID) async throws {
        await MainActor.run {
            self.routineTemplates.removeAll { $0.id == templateId }
        }
    }
    
    func cloneRoutineTemplate(_ template: RoutineTemplate, for teamId: UUID, teamName: String) async throws -> RoutineTemplate {
        let clonedTemplate = RoutineTemplate(
            teamId: teamId,
            teamName: teamName,
            sections: template.sections.map { section in
                RoutineSection(
                    name: section.name,
                    order: section.order,
                    components: section.components.map { component in
                        SectionComponent(
                            category: component.category,
                            count: component.count
                        )
                    }
                )
            }
        )
        
        try await saveRoutineTemplate(clonedTemplate)
        return clonedTemplate
    }
    
    // MARK: - Run Record Management
    func fetchRunRecords(for teamId: String?) async throws -> [RunRecord] {
        if let teamId = teamId, let teamUUID = UUID(uuidString: teamId) {
            return runRecords.filter { $0.teamId == teamUUID }
        }
        return runRecords
    }
    
    func saveRunRecord(_ record: RunRecord) async throws {
        await MainActor.run {
            if let index = self.runRecords.firstIndex(where: { $0.id == record.id }) {
                self.runRecords[index] = record
            } else {
                self.runRecords.append(record)
            }
        }
    }
    
    func deleteRunRecord(_ recordId: UUID) async throws {
        await MainActor.run {
            self.runRecords.removeAll { $0.id == recordId }
        }
    }
    
    // MARK: - Helper Methods
    private func updateTeamStats(for teamId: String) async {
        let teamAttempts = attempts.filter { $0.teamId == teamId }
        let totalAttempts = teamAttempts.count
        let successfulAttempts = teamAttempts.filter { $0.type == .stunt }.count
        let totalDeductions = teamAttempts.reduce(0) { $0 + ($1.deduction ?? 0) }
        
        let hitRate = totalAttempts > 0 ? Double(successfulAttempts) / Double(totalAttempts) * 100 : 0
        
        if let team = teams.first(where: { $0.id == teamId }) {
            var updatedTeam = team
            updatedTeam.hitRate = hitRate
            updatedTeam.totalDeductions = totalDeductions
            updatedTeam.attempts = totalAttempts
            
            try? await saveTeam(updatedTeam)
        }
    }
}

// MARK: - Mock Data Service for Preview
class MockDataService: DataServiceProtocol, ObservableObject {
    @Published var teams: [Team] = Team.sampleData
    @Published var attempts: [Attempt] = Attempt.sampleData
    @Published var routineTemplates: [RoutineTemplate] = RoutineTemplate.sampleData
    @Published var runRecords: [RunRecord] = RunRecord.sampleData
    
    func fetchTeams() async throws -> [Team] { return Team.sampleData }
    func saveTeam(_ team: Team) async throws { 
        await MainActor.run {
            if let index = self.teams.firstIndex(where: { $0.id == team.id }) {
                self.teams[index] = team
            } else {
                self.teams.append(team)
            }
        }
    }
    func deleteTeam(_ teamId: String) async throws { 
        await MainActor.run {
            self.teams.removeAll { $0.id == teamId }
        }
    }
    
    func fetchAttempts(for teamId: String?) async throws -> [Attempt] { 
        return teamId != nil ? Attempt.sampleData.filter { $0.teamId == teamId } : Attempt.sampleData 
    }
    func saveAttempt(_ attempt: Attempt) async throws { 
        await MainActor.run {
            if let index = self.attempts.firstIndex(where: { $0.id == attempt.id }) {
                self.attempts[index] = attempt
            } else {
                self.attempts.insert(attempt, at: 0)
            }
        }
    }
    func deleteAttempt(_ attemptId: String) async throws { 
        await MainActor.run {
            self.attempts.removeAll { $0.id == attemptId }
        }
    }
    
    func fetchRoutineTemplates(for teamId: String?) async throws -> [RoutineTemplate] { 
        if let teamId = teamId {
            if let teamUUID = UUID(uuidString: teamId) {
                return RoutineTemplate.sampleData.filter { $0.teamId == teamUUID }
            } else {
                return RoutineTemplate.sampleData.filter { $0.teamName == teamId }
            }
        }
        return RoutineTemplate.sampleData 
    }
    func saveRoutineTemplate(_ template: RoutineTemplate) async throws { 
        await MainActor.run {
            if let index = self.routineTemplates.firstIndex(where: { $0.id == template.id }) {
                self.routineTemplates[index] = template
            } else {
                self.routineTemplates.append(template)
            }
        }
    }
    func deleteRoutineTemplate(_ templateId: UUID) async throws { 
        await MainActor.run {
            self.routineTemplates.removeAll { $0.id == templateId }
        }
    }
    func cloneRoutineTemplate(_ template: RoutineTemplate, for teamId: UUID, teamName: String) async throws -> RoutineTemplate {
        let clonedTemplate = RoutineTemplate(
            teamId: teamId,
            teamName: teamName,
            sections: template.sections.map { section in
                RoutineSection(
                    name: section.name,
                    order: section.order,
                    components: section.components.map { component in
                        SectionComponent(
                            category: component.category,
                            count: component.count
                        )
                    }
                )
            }
        )
        
        try await saveRoutineTemplate(clonedTemplate)
        return clonedTemplate
    }
    
    func fetchRunRecords(for teamId: String?) async throws -> [RunRecord] { return RunRecord.sampleData }
    func saveRunRecord(_ record: RunRecord) async throws { }
    func deleteRunRecord(_ recordId: UUID) async throws { }
}