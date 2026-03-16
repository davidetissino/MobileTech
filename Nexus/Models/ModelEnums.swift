import Foundation

enum FollowUpType: String, CaseIterable {
    case email = "email"
    case linkedIn = "linkedIn"
    case call = "call"
    case meeting = "meeting"
    
    var iconName: String {
        switch self {
        case .email: return "envelope"
        case .linkedIn: return "link"
        case .call: return "phone"
        case .meeting: return "person.2"
        }
    }
}

enum FollowUpStatus: String, CaseIterable {
    case pending = "pending"
    case done = "done"
    case snoozed = "snoozed"
}
