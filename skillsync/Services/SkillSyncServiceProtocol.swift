import Foundation

enum APIError: LocalizedError {
    case notConnectedToBackend
    case invalidURL
    case unauthorized
    case serverError(String)
    case decodingError

    var errorDescription: String? {
        switch self {
        case .notConnectedToBackend:
            return "Backend API integration is not enabled yet. Running with local sample data."
        case .invalidURL:
            return "Invalid API endpoint URL."
        case .unauthorized:
            return "Authentication required. Please sign in again."
        case .serverError(let message):
            return message
        case .decodingError:
            return "Failed to parse server response."
        }
    }
}

struct AuthResponse: Codable {
    let token: String
    let user: UserProfile
}

/// Service abstraction matching every endpoint defined in Reference_React_App/src/api.js.
protocol SkillSyncServiceProtocol {
    // Authentication
    func login(email: String, password: String) async throws -> AuthResponse
    func register(name: String, email: String, password: String) async throws -> Void

    // Profile
    func fetchProfile(userId: String) async throws -> UserProfile
    func completeProfile(_ profile: UserProfile) async throws -> UserProfile
    func updateProfile(_ profile: UserProfile) async throws -> UserProfile

    // Dashboard & Projects
    func fetchStatistics() async throws -> DashboardStats
    func fetchProjects() async throws -> [Project]
    func createProject(_ project: Project) async throws -> Project
    func updateProjectStatus(projectId: String, status: ProjectStatus) async throws -> Project

    // Matching & Team
    func fetchMatchedDevelopers() async throws -> [MatchedDeveloper]
    func fetchMatchedProjects() async throws -> [MatchedProject]
    func fetchTeamDevelopers() async throws -> [TeamDeveloper]
    func applyToProject(_ request: ApplicationRequest) async throws -> Void
    func refreshMatches() async throws -> Void

    // Chat
    func fetchConversations(userId: String) async throws -> [ChatConversation]
    func getOrCreateConversation(senderId: String, receiver: UserProfile) async throws -> ChatConversation
    func fetchMessages(conversationId: String) async throws -> [ChatMessage]
    func sendMessage(conversationId: String, senderId: String, content: String) async throws -> ChatMessage

    // Notifications
    func fetchNotifications() async throws -> [AppNotification]
    func markNotificationAsRead(id: String) async throws -> Void
    func acceptApplication(notificationId: String, role: String) async throws -> Void
}
