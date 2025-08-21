import Foundation

// MARK: - Deduction Types
public enum DeductionType: String, CaseIterable, Codable {
    case buildingBobble = "building_bobble"
    case buildingFall = "building_fall"
    case majorBuildingFall = "major_building_fall"
    case athleteFall = "athlete_fall"
    case majorAthleteFall = "major_athlete_fall"
    case missedSkill = "missed_skill"
    
    public var displayName: String {
        switch self {
        case .buildingBobble: return "Building Bobble"
        case .buildingFall: return "Building Fall"
        case .majorBuildingFall: return "Major Building Fall"
        case .athleteFall: return "Athlete Fall"
        case .majorAthleteFall: return "Major Athlete Fall"
        case .missedSkill: return "Missed Skill"
        }
    }
    
    public var emoji: String {
        switch self {
        case .buildingBobble: return "🫧"
        case .buildingFall: return "💥"
        case .majorBuildingFall: return "💥💥"
        case .athleteFall: return "🤸"
        case .majorAthleteFall: return "🤸💥"
        case .missedSkill: return "❌"
        }
    }
    
    public var defaultValue: Double {
        switch self {
        case .buildingBobble: return 0.25
        case .buildingFall: return 0.75
        case .majorBuildingFall: return 1.25
        case .athleteFall: return 0.15
        case .majorAthleteFall: return 0.25
        case .missedSkill: return 0.5
        }
    }
    
    public var category: DeductionCategory {
        switch self {
        case .buildingBobble, .buildingFall, .majorBuildingFall:
            return .building
        case .athleteFall, .majorAthleteFall:
            return .athlete
        case .missedSkill:
            return .skill
        }
    }
}

public enum DeductionCategory: String, CaseIterable, Codable {
    case building = "building"
    case athlete = "athlete"
    case skill = "skill"
    
    public var displayName: String {
        switch self {
        case .building: return "Building"
        case .athlete: return "Athlete"
        case .skill: return "Skill"
        }
    }
    
    public var emoji: String {
        switch self {
        case .building: return "🏗️"
        case .athlete: return "👤"
        case .skill: return "🎯"
        }
    }
}

// MARK: - Athlete Model
public struct Athlete: Codable, Identifiable, Hashable {
    public let id: UUID
    public var name: String
    public var number: String?
    public var position: AthletePosition
    public var teamId: String
    
    public init(id: UUID = UUID(), name: String, number: String? = nil, position: AthletePosition = .base, teamId: String) {
        self.id = id
        self.name = name
        self.number = number
        self.position = position
        self.teamId = teamId
    }
}

public enum AthletePosition: String, CaseIterable, Codable {
    case base = "base"
    case flyer = "flyer"
    case backspot = "backspot"
    case frontspot = "frontspot"
    case tumbler = "tumbler"
    case jumper = "jumper"
    case dancer = "dancer"
    
    public var displayName: String {
        switch self {
        case .base: return "Base"
        case .flyer: return "Flyer"
        case .backspot: return "Backspot"
        case .frontspot: return "Frontspot"
        case .tumbler: return "Tumbler"
        case .jumper: return "Jumper"
        case .dancer: return "Dancer"
        }
    }
    
    public var emoji: String {
        switch self {
        case .base: return "💪"
        case .flyer: return "⭐"
        case .backspot: return "🫂"
        case .frontspot: return "🤝"
        case .tumbler: return "🤸"
        case .jumper: return "💫"
        case .dancer: return "💃"
        }
    }
}

// MARK: - Skill Categories (Legacy - keeping for backward compatibility)
public enum SkillCategory: String, CaseIterable, Codable {
    case stunts = "stunts"
    case tumbling = "tumbling"
    case jumps = "jumps"
    case dance = "dance"
    case pyramids = "pyramids"
    case tosses = "tosses"
    case lifts = "lifts"
    
    public var displayName: String {
        switch self {
        case .stunts: return "Stunts"
        case .tumbling: return "Tumbling"
        case .jumps: return "Jumps"
        case .dance: return "Dance"
        case .pyramids: return "Pyramids"
        case .tosses: return "Tosses"
        case .lifts: return "Lifts"
        }
    }
    
    public var icon: String {
        switch self {
        case .stunts: return "figure.cheerleading"
        case .tumbling: return "figure.gymnastics"
        case .jumps: return "figure.dance"
        case .dance: return "music.note"
        case .pyramids: return "triangle"
        case .tosses: return "arrow.up.circle"
        case .lifts: return "figure.cheerleading"
        }
    }
    
    public var emoji: String {
        switch self {
        case .stunts: return "⭐"
        case .tumbling: return "🤸"
        case .jumps: return "💫"
        case .dance: return "💃"
        case .pyramids: return "🔺"
        case .tosses: return "⬆️"
        case .lifts: return "💪"
        }
    }
    
    public var color: String {
        switch self {
        case .stunts: return "blue"
        case .tumbling: return "green"
        case .jumps: return "orange"
        case .dance: return "purple"
        case .pyramids: return "red"
        case .tosses: return "yellow"
        case .lifts: return "blue"
        }
    }
}

// MARK: - Routine Editor v1 Models

public enum ComponentCategory: String, Codable, CaseIterable, Identifiable {
    case stunts, tumblingRunning, tumblingStanding, jumps, tosses, pyramid, dance
    
    public var id: String { rawValue }
    
    public var displayName: String {
        switch self {
        case .stunts: return "Stunts"
        case .tumblingRunning: return "Running Tumbling"
        case .tumblingStanding: return "Standing Tumbling"
        case .jumps: return "Jumps"
        case .tosses: return "Tosses"
        case .pyramid: return "Pyramid"
        case .dance: return "Dance"
        }
    }
    
    public var emoji: String {
        switch self {
        case .stunts: return "🤸"
        case .tumblingRunning: return "🏃"
        case .tumblingStanding: return "🧍"
        case .jumps: return "🦘"
        case .tosses: return "🎯"
        case .pyramid: return "🏗️"
        case .dance: return "💃"
        }
    }
}

public struct SkillItem: Identifiable, Codable, Equatable {
    public let id: UUID
    public var name: String // e.g., "RO-BHS-Tuck"
    public var reps: Int // occurrences in this section
    public var tags: [String] // optional: ["tuck","BHS","RO"]
    
    public init(id: UUID = UUID(), name: String, reps: Int = 1, tags: [String] = []) {
        self.id = id
        self.name = name
        self.reps = reps
        self.tags = tags
    }
}

public struct RoutineComponent: Identifiable, Codable, Equatable {
    public let id: UUID
    public var category: ComponentCategory
    public var count: Int // quick aggregate
    public var skills: [SkillItem] // detailed breakdown
    
    public static func defaultBuckets() -> [RoutineComponent] {
        ComponentCategory.allCases.map { 
            RoutineComponent(id: UUID(), category: $0, count: 0, skills: []) 
        }
    }
}

public struct RoutineSection: Identifiable, Codable, Equatable {
    public let id: UUID
    public var name: String                  // editable in Section Detail
    public var components: [RoutineComponent]// generic buckets
    public var order: Int                    // maintained by editor list drag
    
    public init(id: UUID = UUID(), name: String = "Section", order: Int, components: [RoutineComponent] = RoutineComponent.defaultBuckets()) {
        self.id = id
        self.name = name
        self.order = order
        self.components = components
    }
    
    // Computed property for total skill count
    public var totalCount: Int {
        components.reduce(0) { $0 + $1.count }
    }
}

public struct RoutineTemplate: Identifiable, Codable, Equatable {
    public let id: UUID
    public var teamId: String
    public var sections: [RoutineSection] // ordered
    public var updatedAt: Date
    
    public init(id: UUID = UUID(), teamId: String, sections: [RoutineSection] = [], updatedAt: Date = Date()) {
        self.id = id
        self.teamId = teamId
        self.sections = sections
        self.updatedAt = updatedAt
    }
}

// MARK: - Run Logging
public struct RunComponentRef: Codable, Identifiable, Hashable {
    public let id: UUID
    public var sectionID: UUID
    public var componentID: UUID
    public var overrideCount: Int?   // optional override for today
    
    public init(id: UUID = UUID(), sectionID: UUID, componentID: UUID, overrideCount: Int? = nil) {
        self.id = id
        self.sectionID = sectionID
        self.componentID = componentID
        self.overrideCount = overrideCount
    }
}

public struct RunRecord: Codable, Identifiable {
    public let id: UUID
    public var teamId: String
    public var templateId: UUID
    public var date: Date
    public var components: [RunComponentRef]
    public var totalScore: Double
    public var notes: String?
    
    public init(id: UUID = UUID(), teamId: String, templateId: UUID, date: Date = Date(), components: [RunComponentRef], totalScore: Double, notes: String? = nil) {
        self.id = id
        self.teamId = teamId
        self.templateId = templateId
        self.date = date
        self.components = components
        self.totalScore = totalScore
        self.notes = notes
    }
}

// MARK: - Sample Data

// Helper function to create seed sections
func seedSections(count: Int) -> [RoutineSection] {
    (0..<count).map { i in
        RoutineSection(
            name: "Section \(i+1)",
            order: i,
            components: RoutineComponent.defaultBuckets()
        )
    }
}

extension RoutineTemplate {
    public static var sampleData: [RoutineTemplate] {
        [
            RoutineTemplate(
                teamId: "team1",
                sections: seedSections(count: 10)
            ),
            RoutineTemplate(
                teamId: "team2",
                sections: seedSections(count: 8)
            )
        ]
    }
}

extension RunRecord {
    static let sampleData: [RunRecord] = [
        RunRecord(
            teamId: "nfinity",
            templateId: UUID(),
            components: [],
            totalScore: 95.5,
            notes: "Great routine, minor stumble on pyramid"
        ),
        RunRecord(
            teamId: "lady-a",
            templateId: UUID(),
            components: [],
            totalScore: 88.0,
            notes: "Basket toss was off"
        ),
        RunRecord(
            teamId: "nfinity",
            templateId: UUID(),
            components: [],
            totalScore: 92.0,
            notes: "Solid performance overall"
        )
    ]
}

extension Athlete {
    public static let sampleData: [Athlete] = [
        // Nfinity Athletes
        Athlete(name: "Sarah Johnson", number: "1", position: .flyer, teamId: "nfinity"),
        Athlete(name: "Mike Chen", number: "2", position: .base, teamId: "nfinity"),
        Athlete(name: "Emily Rodriguez", number: "3", position: .backspot, teamId: "nfinity"),
        Athlete(name: "David Kim", number: "4", position: .base, teamId: "nfinity"),
        Athlete(name: "Jessica Lee", number: "5", position: .tumbler, teamId: "nfinity"),
        Athlete(name: "Alex Thompson", number: "6", position: .jumper, teamId: "nfinity"),
        
        // Lady A Athletes
        Athlete(name: "Ashley Williams", number: "10", position: .flyer, teamId: "lady-a"),
        Athlete(name: "Jordan Davis", number: "11", position: .base, teamId: "lady-a"),
        Athlete(name: "Mia Garcia", number: "12", position: .backspot, teamId: "lady-a"),
        Athlete(name: "Ryan Martinez", number: "13", position: .base, teamId: "lady-a"),
        Athlete(name: "Taylor Brown", number: "14", position: .tumbler, teamId: "lady-a"),
        Athlete(name: "Casey Wilson", number: "15", position: .dancer, teamId: "lady-a"),
        
        // Resistance Athletes
        Athlete(name: "Morgan Taylor", number: "20", position: .flyer, teamId: "resistance"),
        Athlete(name: "Quinn Anderson", number: "21", position: .base, teamId: "resistance"),
        Athlete(name: "Riley Johnson", number: "22", position: .backspot, teamId: "resistance"),
        Athlete(name: "Sam Carter", number: "23", position: .base, teamId: "resistance"),
        Athlete(name: "Jordan Smith", number: "24", position: .tumbler, teamId: "resistance")
    ]
}