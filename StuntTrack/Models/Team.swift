import Foundation

public struct Team: Identifiable, Codable, Equatable {
    public let id: String
    public var name: String
    public var hitRate: Double?
    public var totalDeductions: Double?
    public var attempts: Int?
    public var athletes: [Athlete]
    
    public init(id: String, name: String, hitRate: Double? = nil, totalDeductions: Double? = nil, attempts: Int? = nil, athletes: [Athlete] = []) {
        self.id = id
        self.name = name
        self.hitRate = hitRate
        self.totalDeductions = totalDeductions
        self.attempts = attempts
        self.athletes = athletes
    }
    
    // Computed property for deductions per attempt
    public var deductionsPerAttempt: Double? {
        guard let totalDeductions = totalDeductions,
              let attempts = attempts,
              attempts > 0 else { return nil }
        return totalDeductions / Double(attempts)
    }
    
    // Formatted hit rate for display
    public var formattedHitRate: String {
        if let hitRate = hitRate {
            return "\(Int(round(hitRate)))%"
        }
        return "—"
    }
    
    // Formatted deductions for display
    public var formattedDeductions: String {
        if let totalDeductions = totalDeductions {
            return String(format: "%.2f", totalDeductions)
        }
        return "—"
    }
    
    // Formatted attempts for display
    public var formattedAttempts: String {
        if let attempts = attempts {
            return "\(attempts)"
        }
        return "—"
    }
    
    // Formatted deductions per attempt for display
    public var formattedDeductionsPerAttempt: String {
        if let deductionsPerAttempt = deductionsPerAttempt {
            return String(format: "%.3f", deductionsPerAttempt)
        }
        return "—"
    }
}

// MARK: - Sample Data
extension Team {
    public static let sampleData: [Team] = [
        Team(
            id: "nfinity", 
            name: "Nfinity", 
            hitRate: 92.5, 
            totalDeductions: 1.25, 
            attempts: 135,
            athletes: Athlete.sampleData.filter { $0.teamId == "nfinity" }
        ),
        Team(
            id: "lady-a", 
            name: "Lady A", 
            hitRate: 88.2, 
            totalDeductions: 2.10, 
            attempts: 142,
            athletes: Athlete.sampleData.filter { $0.teamId == "lady-a" }
        ),
        Team(
            id: "resistance", 
            name: "Resistance", 
            hitRate: 95.1, 
            totalDeductions: 0.75, 
            attempts: 128,
            athletes: Athlete.sampleData.filter { $0.teamId == "resistance" }
        ),
        Team(
            id: "rogue-6", 
            name: "Rogue 6", 
            hitRate: 85.7, 
            totalDeductions: 3.20, 
            attempts: 156,
            athletes: []
        ),
        Team(
            id: "mini-mutiny", 
            name: "Mini Mutiny", 
            hitRate: 90.3, 
            totalDeductions: 1.80, 
            attempts: 98,
            athletes: []
        ),
        Team(
            id: "rebellion", 
            name: "Rebellion", 
            hitRate: 87.9, 
            totalDeductions: 2.45, 
            attempts: 167,
            athletes: []
        ),
        Team(
            id: "senior-smack", 
            name: "Senior Smack", 
            hitRate: 93.8, 
            totalDeductions: 1.15, 
            attempts: 134,
            athletes: []
        ),
        Team(
            id: "havoc", 
            name: "Havoc", 
            hitRate: 89.6, 
            totalDeductions: 2.80, 
            attempts: 145,
            athletes: []
        ),
        Team(
            id: "ferocity", 
            name: "Ferocity", 
            hitRate: 91.2, 
            totalDeductions: 1.60, 
            attempts: 138,
            athletes: []
        ),
        Team(
            id: "craze", 
            name: "Craze", 
            hitRate: 86.4, 
            totalDeductions: 3.10, 
            attempts: 152,
            athletes: []
        )
    ]
}
