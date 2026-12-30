import Foundation

// MARK: - User & Profile Models
struct UserProfile: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var email: String
    var title: String
    var experience: String
    var bio: String
    var skills: [String]
    var imageName: String?
    var imageURL: String?
    var overallRating: Double
    var completionRate: Int
    var onTimeDeliveryRate: Int
    var communicationRating: Double
    var skillLevels: [String: Int]
    var projects: [Project]

    var hasCompletedProfile: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case name, email, title, experience, bio, skills, imageURL
        case imageName
        case overallRating, completionRate, onTimeDeliveryRate, communicationRating
        case skillLevels, projects
    }
}

// MARK: - Dashboard Statistics
struct DashboardStats: Codable, Hashable {
    var activeProjects: Int
    var teamMembers: Int
    var completedProjects: Int
    var newMatches: Int
}

// MARK: - Project Models
enum ProjectStatus: String, Codable, CaseIterable, Identifiable {
    case planned = "planned"
    case active = "active"
    case completed = "completed"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .planned: return "Planned"
        case .active: return "Active"
        case .completed: return "Completed"
        }
    }

    var badgeText: String {
        switch self {
        case .planned: return "Planned"
        case .active: return "In Progress"
        case .completed: return "Completed"
        }
    }
}

struct TeamMemberSummary: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var role: String?
}

struct Project: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var description: String
    var techStack: [String]
    var startDate: String?
    var endDate: String?
    var status: ProjectStatus
    var progress: Int?
    var teamMembers: [TeamMemberSummary]
    var imageName: String?
    var imageURL: String?
    var createdBy: String?

    var computedProgress: Int {
        if status == .completed { return 100 }
        if let progress = progress { return progress }
        return DateHelpers.calculateProgress(startDate: startDate, endDate: endDate)
    }

    var displayDueDate: String {
        if let end = endDate, !end.isEmpty { return end }
        return status == .planned ? "Not Started" : "N/A"
    }

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case name, description, techStack, startDate, endDate, status, progress
        case teamMembers, imageName, imageURL, createdBy
    }
}

// MARK: - Matching Models
struct MatchedDeveloper: Identifiable, Codable, Hashable {
    var id: String
    var developer: UserProfile
    var matchPercentage: Int
    var sourceProject: Project?
    var aiReasoning: String
    var connectionReason: String?
}

struct MatchedProject: Identifiable, Codable, Hashable {
    var id: String
    var project: Project
    var matchPercentage: Int
    var aiReasoning: String
}

struct TeamDeveloper: Identifiable, Codable, Hashable {
    var id: String
    var userId: String
    var name: String
    var role: String
    var projectName: String
    var projectId: String
    var status: String
    var avatarName: String?
    var avatarURL: String?
}

// MARK: - Chat Models
struct ChatMessage: Identifiable, Codable, Hashable {
    var id: String
    var conversationId: String
    var senderId: String
    var text: String
    var createdAt: Date

    func isSentBy(currentUserId: String) -> Bool {
        senderId == currentUserId
    }
}

struct ChatConversation: Identifiable, Codable, Hashable {
    var id: String
    var participantId: String
    var participantName: String
    var participantRole: String
    var avatarName: String?
    var avatarURL: String?
    var lastMessage: String
    var updatedAt: Date
}

// MARK: - Notification Models
enum NotificationType: String, Codable, CaseIterable, Identifiable {
    case application = "application"
    case match = "match"
    case all = "all"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .application: return "Applications"
        case .match: return "New Matches"
        case .all: return "All Notifications"
        }
    }

    var iconAssetName: String {
        switch self {
        case .application: return "icon_devreq"
        case .match: return "icon_new_project"
        case .all: return "icon_document"
        }
    }
}

struct AppNotification: Identifiable, Codable, Hashable {
    var id: String
    var title: String
    var message: String
    var type: NotificationType
    var relatedId: String?
    var isRead: Bool
    var createdAt: Date
    var acceptedRole: String?
}

// MARK: - Application Submission & Banner
struct ApplicationRequest: Codable, Hashable {
    var projectId: String
    var name: String
    var email: String
    var message: String
}

enum ApplicationBannerState: Equatable {
    case processing
    case success(String)
    case error(String)
}
