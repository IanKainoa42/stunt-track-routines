import Foundation
import Combine
import SwiftUI

// MARK: - Data Service Protocol
protocol DataServiceProtocol: ObservableObject {
    func fetchTeams() async throws -> [Team]
    func saveTeam(_ team: Team) async throws
    func deleteTeam(_ teamId: String) async throws
    
    func fetchAthletes(for teamId: String?) async throws -> [Athlete]
    func saveAthlete(_ athlete: Athlete) async throws
    func deleteAthlete(_ athleteId: UUID) async throws
    
    func fetchAttempts(for teamId: String?) async throws -> [Attempt]
    func saveAttempt(_ attempt: Attempt) async throws
    func deleteAttempt(_ attemptId: String) async throws
    
    func fetchRoutineTemplates(for teamId: String?) async throws -> [RoutineTemplate]
    func saveRoutineTemplate(_ template: RoutineTemplate) async throws
    func deleteRoutineTemplate(_ templateId: UUID) async throws
    func fetchRoutineTemplateById(_ templateId: UUID) async throws -> RoutineTemplate?
    func upsertRoutineTemplate(_ template: RoutineTemplate) async throws
    
    func fetchRunRecords(for teamId: String?) async throws -> [RunRecord]
    func saveRunRecord(_ record: RunRecord) async throws
    func deleteRunRecord(_ recordId: UUID) async throws
    
    func getRunThruStats(for teamId: String) -> [RunThruType: RunThruStats]
    func getRoutineSectionStats(for teamId: String) -> [UUID: RoutineSectionStats]
    func getSkillCategoryStats(for teamId: String) -> [ComponentCategory: SkillCategoryStats]
    func getAthleteStats(for athleteId: UUID) -> AthleteStats?
}

// MARK: - Data Service Implementation
class DataService: DataServiceProtocol {
    static let shared = DataService()
    
    @Published var teams: [Team] = []
    @Published var attempts: [Attempt] = []
    @Published var routineTemplates: [RoutineTemplate] = []
    @Published var runRecords: [RunRecord] = []
    
    private init() {
        loadInitialData()
    }
    
    // MARK: - Initial Data Loading
    private func loadInitialData() {
        self.teams = Team.sampleData
        self.attempts = Attempt.sampleData
        self.routineTemplates = RoutineTemplate.sampleData
        self.runRecords = RunRecord.sampleData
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
            self.attempts.removeAll { $0.teamId == teamId }
            // Remove routine templates and run records for this team
            self.routineTemplates.removeAll { $0.teamId == teamId }
            self.runRecords.removeAll { $0.teamId == teamId }
        }
    }
    
    // MARK: - Athlete Management
    func fetchAthletes(for teamId: String?) async throws -> [Athlete] {
        if let teamId = teamId {
            return teams.first(where: { $0.id == teamId })?.athletes ?? []
        }
        return []
    }
    
    func saveAthlete(_ athlete: Athlete) async throws {
        await MainActor.run {
            if let teamIndex = teams.firstIndex(where: { $0.id == athlete.teamId }) {
                if let athleteIndex = teams[teamIndex].athletes.firstIndex(where: { $0.id == athlete.id }) {
                    teams[teamIndex].athletes[athleteIndex] = athlete
                } else {
                    teams[teamIndex].athletes.append(athlete)
                }
            }
        }
    }
    
    func deleteAthlete(_ athleteId: UUID) async throws {
        await MainActor.run {
            for teamIndex in teams.indices {
                teams[teamIndex].athletes.removeAll { $0.id == athleteId }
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
            return routineTemplates.filter { $0.teamId == teamId }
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
    
    func fetchRoutineTemplateById(_ templateId: UUID) async throws -> RoutineTemplate? {
        return routineTemplates.first { $0.id == templateId }
    }
    
    func upsertRoutineTemplate(_ template: RoutineTemplate) async throws {
        await MainActor.run {
            if let index = self.routineTemplates.firstIndex(where: { $0.id == template.id }) {
                self.routineTemplates[index] = template
            } else {
                self.routineTemplates.append(template)
            }
        }
    }
    
    // MARK: - Run Record Management
    func fetchRunRecords(for teamId: String?) async throws -> [RunRecord] {
        if let teamId = teamId {
            return runRecords.filter { $0.teamId == teamId }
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
        let successfulAttempts = teamAttempts.filter { $0.type == AttemptType.stunt }.count
        let totalDeductions = teamAttempts.reduce(0) { $0 + $1.totalDeduction }
        
        let overallHitRate = totalAttempts > 0 ? Double(successfulAttempts) / Double(totalAttempts) * 100 : 0
        
        if let teamIndex = teams.firstIndex(where: { $0.id == teamId }) {
            var updatedTeam = teams[teamIndex]
            updatedTeam.hitRate = overallHitRate
            updatedTeam.totalDeductions = totalDeductions
            updatedTeam.attempts = totalAttempts
            
            try? await saveTeam(updatedTeam)
        }
    }
    
    // MARK: - Run Thru Analysis Methods
    func getRunThruStats(for teamId: String) -> [RunThruType: RunThruStats] {
        let teamAttempts = attempts.filter { $0.teamId == teamId }
        var stats: [RunThruType: RunThruStats] = [:]
        
        for runThruType in RunThruType.allCases {
            let runThruAttempts = teamAttempts.filter { $0.runThruType == runThruType }
            if !runThruAttempts.isEmpty {
                let totalAttempts = runThruAttempts.count
                let successfulAttempts = runThruAttempts.filter { $0.type == .stunt }.count
                let totalDeductions = runThruAttempts.reduce(0) { $0 + $1.totalDeduction }
                let hitRate = totalAttempts > 0 ? Double(successfulAttempts) / Double(totalAttempts) * 100 : 0
                
                stats[runThruType] = RunThruStats(
                    totalAttempts: totalAttempts,
                    successfulAttempts: successfulAttempts,
                    totalDeductions: totalDeductions,
                    hitRate: hitRate
                )
            }
        }
        
        return stats
    }
    
    // MARK: - Routine Section Analysis Methods
    func getRoutineSectionStats(for teamId: String) -> [UUID: RoutineSectionStats] {
        let teamAttempts = attempts.filter { $0.teamId == teamId }
        var stats: [UUID: RoutineSectionStats] = [:]
        
        // Get all unique section IDs from attempts
        let sectionIds = Set(teamAttempts.flatMap { $0.routineSections })
        
        for sectionId in sectionIds {
            let sectionAttempts = teamAttempts.filter { $0.routineSections.contains(sectionId) }
            if !sectionAttempts.isEmpty {
                let totalAttempts = sectionAttempts.count
                let successfulAttempts = sectionAttempts.filter { $0.type == .stunt }.count
                let totalDeductions = sectionAttempts.reduce(0) { $0 + $1.totalDeduction }
                let hitRate = totalAttempts > 0 ? Double(successfulAttempts) / Double(totalAttempts) * 100 : 0
                
                stats[sectionId] = RoutineSectionStats(
                    sectionId: sectionId,
                    totalAttempts: totalAttempts,
                    successfulAttempts: successfulAttempts,
                    totalDeductions: totalDeductions,
                    hitRate: hitRate
                )
            }
        }
        
        return stats
    }
    
    // MARK: - Skill Category Analysis Methods
    func getSkillCategoryStats(for teamId: String) -> [ComponentCategory: SkillCategoryStats] {
        let teamAttempts = attempts.filter { $0.teamId == teamId }
        var stats: [ComponentCategory: SkillCategoryStats] = [:]
        
        for category in ComponentCategory.allCases {
            let categoryAttempts = teamAttempts.filter { $0.skillCategories.contains(category) }
            if !categoryAttempts.isEmpty {
                let totalAttempts = categoryAttempts.count
                let successfulAttempts = categoryAttempts.filter { $0.type == .stunt }.count
                let totalDeductions = categoryAttempts.reduce(0) { $0 + $1.totalDeduction }
                let hitRate = totalAttempts > 0 ? Double(successfulAttempts) / Double(totalAttempts) * 100 : 0
                
                stats[category] = SkillCategoryStats(
                    category: category,
                    totalAttempts: totalAttempts,
                    successfulAttempts: successfulAttempts,
                    totalDeductions: totalDeductions,
                    hitRate: hitRate
                )
            }
        }
        
        return stats
    }
    
    func getAthleteStats(for athleteId: UUID) -> AthleteStats? {
        // This method needs to be implemented to fetch athlete-specific stats
        // For now, it will return nil as the data structure is not fully defined
        return nil
    }
}

// MARK: - Run Thru Stats Model
struct RunThruStats {
    let totalAttempts: Int
    let successfulAttempts: Int
    let totalDeductions: Double
    let hitRate: Double
    
    var formattedHitRate: String {
        return "\(Int(round(hitRate)))%"
    }
    
    var formattedDeductions: String {
        return String(format: "%.2f", totalDeductions)
    }
}

// MARK: - Routine Section Stats Model
struct RoutineSectionStats {
    let sectionId: UUID
    let totalAttempts: Int
    let successfulAttempts: Int
    let totalDeductions: Double
    let hitRate: Double
    
    var formattedHitRate: String {
        return "\(Int(round(hitRate)))%"
    }
    
    var formattedDeductions: String {
        return String(format: "%.2f", totalDeductions)
    }
}

// MARK: - Skill Category Stats Model
struct SkillCategoryStats {
    let category: ComponentCategory
    let totalAttempts: Int
    let successfulAttempts: Int
    let totalDeductions: Double
    let hitRate: Double
    
    var formattedHitRate: String {
        return "\(Int(round(hitRate)))%"
    }
    
    var formattedDeductions: String {
        return String(format: "%.2f", totalDeductions)
    }
}

// MARK: - Athlete Stats Model
struct AthleteStats {
    let athleteId: UUID
    let totalAttempts: Int
    let successfulAttempts: Int
    let totalDeductions: Double
    let hitRate: Double
    let deductionBreakdown: [DeductionType: Int] // Count of each deduction type
    
    var formattedHitRate: String {
        return "\(Int(round(hitRate)))%"
    }
    
    var formattedDeductions: String {
        return String(format: "%.2f", totalDeductions)
    }
    
    var mostCommonDeduction: DeductionType? {
        return deductionBreakdown.max(by: { $0.value < $1.value })?.key
    }
}

// MARK: - Mock Data Service for Preview
class MockDataService: DataServiceProtocol {
    @Published var teams: [Team] = Team.sampleData
    @Published var attempts: [Attempt] = Attempt.sampleData
    @Published var routineTemplates: [RoutineTemplate] = RoutineTemplate.sampleData
    @Published var runRecords: [RunRecord] = RunRecord.sampleData
    
    func fetchTeams() async throws -> [Team] { return Team.sampleData }
    func saveTeam(_ team: Team) async throws { }
    func deleteTeam(_ teamId: String) async throws { }
    
    func fetchAthletes(for teamId: String?) async throws -> [Athlete] {
        return teamId != nil ? Team.sampleData.first(where: { $0.id == teamId })?.athletes ?? [] : []
    }
    func saveAthlete(_ athlete: Athlete) async throws { }
    func deleteAthlete(_ athleteId: UUID) async throws { }
    
    func fetchAttempts(for teamId: String?) async throws -> [Attempt] { 
        return teamId != nil ? Attempt.sampleData.filter { $0.teamId == teamId } : Attempt.sampleData 
    }
    func saveAttempt(_ attempt: Attempt) async throws { }
    func deleteAttempt(_ attemptId: String) async throws { }
    
    func fetchRoutineTemplates(for teamId: String?) async throws -> [RoutineTemplate] { 
        return RoutineTemplate.sampleData 
    }
    func saveRoutineTemplate(_ template: RoutineTemplate) async throws { }
    func deleteRoutineTemplate(_ templateId: UUID) async throws { }
    func fetchRoutineTemplateById(_ templateId: UUID) async throws -> RoutineTemplate? {
        return RoutineTemplate.sampleData.first { $0.id == templateId }
    }
    func upsertRoutineTemplate(_ template: RoutineTemplate) async throws { }
    
    func fetchRunRecords(for teamId: String?) async throws -> [RunRecord] { return RunRecord.sampleData }
    func saveRunRecord(_ record: RunRecord) async throws { }
    func deleteRunRecord(_ recordId: UUID) async throws { }
    
    func getRunThruStats(for teamId: String) -> [RunThruType: RunThruStats] {
        let teamAttempts = attempts.filter { $0.teamId == teamId }
        var stats: [RunThruType: RunThruStats] = [:]
        
        for runThruType in RunThruType.allCases {
            let runThruAttempts = teamAttempts.filter { $0.runThruType == runThruType }
            if !runThruAttempts.isEmpty {
                let totalAttempts = runThruAttempts.count
                let successfulAttempts = runThruAttempts.filter { $0.type == .stunt }.count
                let totalDeductions = runThruAttempts.reduce(0) { $0 + $1.totalDeduction }
                let hitRate = totalAttempts > 0 ? Double(successfulAttempts) / Double(totalAttempts) * 100 : 0
                
                stats[runThruType] = RunThruStats(
                    totalAttempts: totalAttempts,
                    successfulAttempts: successfulAttempts,
                    totalDeductions: totalDeductions,
                    hitRate: hitRate
                )
            }
        }
        
        return stats
    }
    
    func getRoutineSectionStats(for teamId: String) -> [UUID: RoutineSectionStats] {
        let teamAttempts = attempts.filter { $0.teamId == teamId }
        var stats: [UUID: RoutineSectionStats] = [:]
        
        // Get all unique section IDs from attempts
        let sectionIds = Set(teamAttempts.flatMap { $0.routineSections })
        
        for sectionId in sectionIds {
            let sectionAttempts = teamAttempts.filter { $0.routineSections.contains(sectionId) }
            if !sectionAttempts.isEmpty {
                let totalAttempts = sectionAttempts.count
                let successfulAttempts = sectionAttempts.filter { $0.type == .stunt }.count
                let totalDeductions = sectionAttempts.reduce(0) { $0 + $1.totalDeduction }
                let hitRate = totalAttempts > 0 ? Double(successfulAttempts) / Double(totalAttempts) * 100 : 0
                
                stats[sectionId] = RoutineSectionStats(
                    sectionId: sectionId,
                    totalAttempts: totalAttempts,
                    successfulAttempts: successfulAttempts,
                    totalDeductions: totalDeductions,
                    hitRate: hitRate
                )
            }
        }
        
        return stats
    }
    
    func getSkillCategoryStats(for teamId: String) -> [ComponentCategory: SkillCategoryStats] {
        let teamAttempts = attempts.filter { $0.teamId == teamId }
        var stats: [ComponentCategory: SkillCategoryStats] = [:]
        
        for category in ComponentCategory.allCases {
            let categoryAttempts = teamAttempts.filter { $0.skillCategories.contains(category) }
            if !categoryAttempts.isEmpty {
                let totalAttempts = categoryAttempts.count
                let successfulAttempts = categoryAttempts.filter { $0.type == .stunt }.count
                let totalDeductions = categoryAttempts.reduce(0) { $0 + $1.totalDeduction }
                let hitRate = totalAttempts > 0 ? Double(successfulAttempts) / Double(totalAttempts) * 100 : 0
                
                stats[category] = SkillCategoryStats(
                    category: category,
                    totalAttempts: totalAttempts,
                    successfulAttempts: successfulAttempts,
                    totalDeductions: totalDeductions,
                    hitRate: hitRate
                )
            }
        }
        
        return stats
    }
    
    func getAthleteStats(for athleteId: UUID) -> AthleteStats? {
        // This method needs to be implemented to fetch athlete-specific stats
        // For now, it will return nil as the data structure is not fully defined
        return nil
    }
}
