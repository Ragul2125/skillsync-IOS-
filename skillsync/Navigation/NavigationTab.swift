import SwiftUI

enum NavigationTab: Int, CaseIterable, Identifiable {
    case dashboard = 0
    case profile = 1
    case matches = 2
    case projects = 3
    case chat = 4

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .dashboard: return "Dashboard"
        case .profile: return "Profile"
        case .matches: return "Matches"
        case .projects: return "Projects"
        case .chat: return "Chat"
        }
    }

    var systemIcon: String {
        switch self {
        case .dashboard: return "square.grid.2x2"
        case .profile: return "person.circle"
        case .matches: return "brain.head.profile"
        case .projects: return "map"
        case .chat: return "bubble.left.and.bubble.right"
        }
    }
}
