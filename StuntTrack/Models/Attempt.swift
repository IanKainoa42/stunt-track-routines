import Foundation

struct Attempt: Identifiable, Codable {
    let id: String
    let teamId: String
    let type: AttemptType
    let deduction: Double?
    let timestamp: Date
    let notes: String?
    
    init(id: String = UUID().uuidString, teamId: String, type: AttemptType, deduction: Double? = nil, timestamp: Date = Date(), notes: String? = nil) {
        self.id = id
        self.teamId = teamId
        self.type = type
        self.deduction = deduction
        self.timestamp = timestamp
        self.notes = notes
    }
}

enum AttemptType: String, CaseIterable, Codable {
    case stunt = "stunt"
    case fall = "fall"
    case bubble = "bubble"
    case tumble = "tumble"
    case touch = "touch"
    case mess = "mess"
    
    var displayName: String {
        switch self {
        case .stunt: return "Stunt"
        case .fall: return "Fall"
        case .bubble: return "Bubble"
        case .tumble: return "Tumble Touch"
        case .touch: return "Touch"
        case .mess: return "Mess"
        }
    }
    
    var color: String {
        switch self {
        case .stunt: return "green"
        case .fall: return "red"
        case .bubble: return "yellow"
        case .tumble: return "orange"
        case .touch: return "blue"
        case .mess: return "purple"
        }
    }
    
    var emoji: String {
        switch self {
        case .stunt: return "⭐"
        case .fall: return "💥"
        case .bubble: return "🫧"
        case .tumble: return "🤸"
        case .touch: return "👆"
        case .mess: return "💩"
        }
    }
    
    var isSuccessful: Bool {
        return self == .stunt
    }
}

// MARK: - Sample Data
extension Attempt {
    static let sampleData: [Attempt] = [
        Attempt(teamId: "nfinity", type: .stunt, timestamp: Date().addingTimeInterval(-3600)),
        Attempt(teamId: "nfinity", type: .fall, deduction: 0.5, timestamp: Date().addingTimeInterval(-1800)),
        Attempt(teamId: "lady-a", type: .stunt, timestamp: Date().addingTimeInterval(-900)),
        Attempt(teamId: "lady-a", type: .bubble, timestamp: Date().addingTimeInterval(-300))
    ]
}
