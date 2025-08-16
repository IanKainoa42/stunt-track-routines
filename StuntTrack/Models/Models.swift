import Foundation

// MARK: - Template Model
public struct SectionComponent: Codable, Identifiable, Hashable {
    public let id: UUID
    public var category: SkillCategory
    public var count: Int
    
    public init(id: UUID = UUID(), category: SkillCategory, count: Int) {
        self.id = id
        self.category = category
        self.count = count
    }
}

public struct RoutineSection: Codable, Identifiable {
    public let id: UUID
    public var name: String         // e.g., "Section 1"
    public var order: Int
    public var components: [SectionComponent]
    
    public init(id: UUID = UUID(), name: String, order: Int, components: [SectionComponent]) {
        self.id = id
        self.name = name
        self.order = order
        self.components = components
    }
}

public struct RoutineTemplate: Codable, Identifiable {
    public let id: UUID
    public var teamId: UUID
    public var teamName: String
    public var sections: [RoutineSection]   // ordered
    
    public init(id: UUID = UUID(), teamId: UUID, teamName: String, sections: [RoutineSection]) {
        self.id = id
        self.teamId = teamId
        self.teamName = teamName
        self.sections = sections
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
    public var teamId: UUID
    public var templateId: UUID
    public var date: Date
    public var components: [RunComponentRef]
    public var totalScore: Double
    public var notes: String?
    
    public init(id: UUID = UUID(), teamId: UUID, templateId: UUID, date: Date = Date(), components: [RunComponentRef], totalScore: Double, notes: String? = nil) {
        self.id = id
        self.teamId = teamId
        self.templateId = templateId
        self.date = date
        self.components = components
        self.totalScore = totalScore
        self.notes = notes
    }
}

// MARK: - Skill Categories
public enum SkillCategory: String, CaseIterable, Codable {
    case stunts = "stunts"
    case tumbling = "tumbling"
    case jumps = "jumps"
    case dance = "dance"
    case pyramids = "pyramids"
    case tosses = "tosses"
    
    public var displayName: String {
        switch self {
        case .stunts: return "Stunts"
        case .tumbling: return "Tumbling"
        case .jumps: return "Jumps"
        case .dance: return "Dance"
        case .pyramids: return "Pyramids"
        case .tosses: return "Tosses"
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
        }
    }
}