import Foundation

public struct Team: Identifiable, Codable {
    public let id: String
    public var name: String
    public var hitRate: Double?
    public var totalDeductions: Double?
    public var attempts: Int?
    
    public init(id: String, name: String, hitRate: Double? = nil, totalDeductions: Double? = nil, attempts: Int? = nil) {
        self.id = id
        self.name = name
        self.hitRate = hitRate
        self.totalDeductions = totalDeductions
        self.attempts = attempts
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
        Team(id: "nfinity", name: "Nfinity", hitRate: 92.5, totalDeductions: 1.25, attempts: 135),
        Team(id: "lady-a", name: "Lady A", hitRate: 88.2, totalDeductions: 2.10, attempts: 142),
        Team(id: "resistance", name: "Resistance", hitRate: 95.1, totalDeductions: 0.75, attempts: 128),
        Team(id: "rogue-6", name: "Rogue 6", hitRate: 85.7, totalDeductions: 3.20, attempts: 156),
        Team(id: "mini-mutiny", name: "Mini Mutiny", hitRate: 90.3, totalDeductions: 1.80, attempts: 98),
        Team(id: "rebellion", name: "Rebellion", hitRate: 87.9, totalDeductions: 2.45, attempts: 167),
        Team(id: "senior-smack", name: "Senior Smack", hitRate: 93.8, totalDeductions: 1.15, attempts: 134),
        Team(id: "havoc", name: "Havoc", hitRate: 89.6, totalDeductions: 2.80, attempts: 145),
        Team(id: "ferocity", name: "Ferocity", hitRate: 91.2, totalDeductions: 1.60, attempts: 138),
        Team(id: "craze", name: "Craze", hitRate: 86.4, totalDeductions: 3.10, attempts: 152)
    ]
}
