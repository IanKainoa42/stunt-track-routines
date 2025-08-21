import Foundation

public struct Attempt: Identifiable, Codable {
    public let id: String
    public let teamId: String
    public let type: AttemptType
    public let runThruType: RunThruType
    public let routineSections: [UUID]
    public let skillCategories: [ComponentCategory]
    public let deductions: [DeductionEntry]
    public let timestamp: Date
    public let notes: String?
    
    public init(id: String = UUID().uuidString, teamId: String, type: AttemptType, runThruType: RunThruType = .fullOut, routineSections: [UUID] = [], skillCategories: [ComponentCategory] = [], deductions: [DeductionEntry] = [], timestamp: Date = Date(), notes: String? = nil) {
        self.id = id
        self.teamId = teamId
        self.type = type
        self.runThruType = runThruType
        self.routineSections = routineSections
        self.skillCategories = skillCategories
        self.deductions = deductions
        self.timestamp = timestamp
        self.notes = notes
    }
    
    // Computed property for total deduction amount
    public var totalDeduction: Double {
        return deductions.reduce(0) { $0 + $1.amount }
    }
    
    // Backward compatibility
    public var deduction: Double? {
        return deductions.isEmpty ? nil : totalDeduction
    }
}

// MARK: - Deduction Entry
public struct DeductionEntry: Codable, Identifiable, Hashable {
    public let id: UUID
    public let type: DeductionType
    public let amount: Double
    public let athletes: [UUID]  // Array of athlete IDs involved in this deduction
    public let notes: String?
    
    public init(id: UUID = UUID(), type: DeductionType, amount: Double, athletes: [UUID] = [], notes: String? = nil) {
        self.id = id
        self.type = type
        self.amount = amount
        self.athletes = athletes
        self.notes = notes
    }
}

public enum RunThruType: String, CaseIterable, Codable {
    case fullOut = "full_out"
    case tumbleFullOut = "tumble_full_out"
    case stuntFullOut = "stunt_full_out"
    case sectionPractice = "section_practice"
    
    public var displayName: String {
        switch self {
        case .fullOut: return "Full Out"
        case .tumbleFullOut: return "Tumble Full Out"
        case .stuntFullOut: return "Stunt Full Out"
        case .sectionPractice: return "Section Practice"
        }
    }
    
    public var emoji: String {
        switch self {
        case .fullOut: return "🏃‍♀️"
        case .tumbleFullOut: return "🤸"
        case .stuntFullOut: return "⭐"
        case .sectionPractice: return "📝"
        }
    }
    
    public var description: String {
        switch self {
        case .fullOut: return "Complete routine run through"
        case .tumbleFullOut: return "All tumble passes in routine"
        case .stuntFullOut: return "All stunts and lifts in routine"
        case .sectionPractice: return "Practice specific sections"
        }
    }
    
    // Returns the component categories that should be included for this run thru type
    public var includedComponentCategories: [ComponentCategory] {
        switch self {
        case .fullOut:
            return ComponentCategory.allCases
        case .tumbleFullOut:
            return [.tumblingRunning, .tumblingStanding]
        case .stuntFullOut:
            return [.stunts, .pyramid, .tosses]
        case .sectionPractice:
            return [] // Will be determined by selected sections
        }
    }
}

public enum AttemptType: String, CaseIterable, Codable {
    case stunt = "stunt"
    case fall = "fall"
    case bubble = "bubble"
    case tumble = "tumble"
    case touch = "touch"
    case mess = "mess"
    
    public var displayName: String {
        switch self {
        case .stunt: return "Stunt"
        case .fall: return "Fall"
        case .bubble: return "Bubble"
        case .tumble: return "Tumble Touch"
        case .touch: return "Touch"
        case .mess: return "Mess"
        }
    }
    
    public var color: String {
        switch self {
        case .stunt: return "green"
        case .fall: return "red"
        case .bubble: return "yellow"
        case .tumble: return "orange"
        case .touch: return "blue"
        case .mess: return "purple"
        }
    }
    
    public var emoji: String {
        switch self {
        case .stunt: return "⭐"
        case .fall: return "💥"
        case .bubble: return "🫧"
        case .tumble: return "🤸"
        case .touch: return "👆"
        case .mess: return "💩"
        }
    }
    
    public var isSuccessful: Bool {
        return self == .stunt
    }
}

// MARK: - Sample Data
extension Attempt {
    public static let sampleData: [Attempt] = [
        Attempt(
            teamId: "nfinity", 
            type: .stunt, 
            runThruType: .fullOut,
            routineSections: [UUID()],
            skillCategories: [.stunts, .jumps],
            timestamp: Date().addingTimeInterval(-3600)
        ),
        Attempt(
            teamId: "nfinity", 
            type: .fall, 
            runThruType: .fullOut,
            routineSections: [UUID()],
            skillCategories: [.stunts],
            deductions: [DeductionEntry(type: .buildingFall, amount: 0.5)],
            timestamp: Date().addingTimeInterval(-1800)
        ),
        Attempt(
            teamId: "lady-a", 
            type: .stunt, 
            runThruType: .stuntFullOut,
            routineSections: [UUID()],
            skillCategories: [.tumblingRunning],
            timestamp: Date().addingTimeInterval(-900)
        ),
        Attempt(
            teamId: "lady-a", 
            type: .bubble, 
            runThruType: .tumbleFullOut,
            routineSections: [UUID()],
            skillCategories: [.jumps],
            timestamp: Date().addingTimeInterval(-300)
        )
    ]
}
