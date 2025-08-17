import Foundation

// MARK: - Routine Template Models
struct RoutineTemplate: Identifiable, Codable {
    let id: UUID
    let teamId: UUID
    let teamName: String
    var sections: [RoutineSection]
    let createdAt: Date
    var updatedAt: Date
    
    init(id: UUID = UUID(), teamId: UUID, teamName: String, sections: [RoutineSection] = [], createdAt: Date = Date(), updatedAt: Date = Date()) {
        self.id = id
        self.teamId = teamId
        self.teamName = teamName
        self.sections = sections
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

struct RoutineSection: Identifiable, Codable {
    let id: UUID
    var name: String
    var order: Int
    var components: [SectionComponent]
    
    init(id: UUID = UUID(), name: String, order: Int, components: [SectionComponent] = []) {
        self.id = id
        self.name = name
        self.order = order
        self.components = components
    }
}

struct SectionComponent: Identifiable, Codable {
    let id: UUID
    var category: ComponentCategory
    var count: Int
    
    init(id: UUID = UUID(), category: ComponentCategory, count: Int) {
        self.id = id
        self.category = category
        self.count = count
    }
}

enum ComponentCategory: String, CaseIterable, Codable {
    case pyramid = "pyramid"
    case basket = "basket"
    case stunt = "stunt"
    case tumbling = "tumbling"
    case dance = "dance"
    case jump = "jump"
    
    var displayName: String {
        switch self {
        case .pyramid: return "Pyramid"
        case .basket: return "Basket"
        case .stunt: return "Stunt"
        case .tumbling: return "Tumbling"
        case .dance: return "Dance"
        case .jump: return "Jump"
        }
    }
    
    var emoji: String {
        switch self {
        case .pyramid: return "🔺"
        case .basket: return "🧺"
        case .stunt: return "⭐"
        case .tumbling: return "🤸"
        case .dance: return "💃"
        case .jump: return "🦘"
        }
    }
}

struct RunRecord: Identifiable, Codable {
    let id: UUID
    let teamId: UUID
    let routineTemplateId: UUID
    var score: Double?
    var deductions: Double
    var notes: String?
    let timestamp: Date
    var attempts: [String] // Array of attempt IDs
    
    init(id: UUID = UUID(), teamId: UUID, routineTemplateId: UUID, score: Double? = nil, deductions: Double = 0.0, notes: String? = nil, timestamp: Date = Date(), attempts: [String] = []) {
        self.id = id
        self.teamId = teamId
        self.routineTemplateId = routineTemplateId
        self.score = score
        self.deductions = deductions
        self.notes = notes
        self.timestamp = timestamp
        self.attempts = attempts
    }
    
    var finalScore: Double? {
        guard let score = score else { return nil }
        return max(0, score - deductions)
    }
}

// MARK: - Sample Data
extension RoutineTemplate {
    static let sampleData: [RoutineTemplate] = [
        RoutineTemplate(
            teamId: UUID(),
            teamName: "Nfinity",
            sections: [
                RoutineSection(
                    name: "Opening",
                    order: 1,
                    components: [
                        SectionComponent(category: .dance, count: 8),
                        SectionComponent(category: .jump, count: 4)
                    ]
                ),
                RoutineSection(
                    name: "Stunts",
                    order: 2,
                    components: [
                        SectionComponent(category: .stunt, count: 12),
                        SectionComponent(category: .basket, count: 2)
                    ]
                ),
                RoutineSection(
                    name: "Pyramid",
                    order: 3,
                    components: [
                        SectionComponent(category: .pyramid, count: 1),
                        SectionComponent(category: .tumbling, count: 6)
                    ]
                )
            ]
        )
    ]
}

extension RunRecord {
    static let sampleData: [RunRecord] = []
}