import Foundation
import SwiftUI

enum AppRoute: Equatable {
    case login
    case profileSetup
    case main
}

enum MatchesSubTab: Int, CaseIterable, Identifiable {
    case talent = 0
    case insights = 1

    var id: Int { rawValue }
    var title: String {
        switch self {
        case .talent: return "Talent"
        case .insights: return "Insights"
        }
    }
}

enum ProjectsSubTab: Int, CaseIterable, Identifiable {
    case ongoing = 0
    case completed = 1
    case planned = 2

    var id: Int { rawValue }
    var title: String {
        switch self {
        case .ongoing: return "Ongoing"
        case .completed: return "Completed"
        case .planned: return "New"
        }
    }
}

enum ChatSubTab: Int, CaseIterable, Identifiable {
    case teamChat = 0
    case notifications = 1

    var id: Int { rawValue }
    var title: String {
        switch self {
        case .teamChat: return "Team Chat"
        case .notifications: return "Notifications"
        }
    }
}

@MainActor
final class AppState: ObservableObject {
    let service: SkillSyncServiceProtocol

    // Auth & Navigation
    @Published var route: AppRoute = .login
    @Published var selectedTab: NavigationTab = .dashboard
    @Published var matchesSubTab: MatchesSubTab = .talent
    @Published var projectsSubTab: ProjectsSubTab = .ongoing
    @Published var chatSubTab: ChatSubTab = .teamChat
    @Published var isChatListVisible: Bool = true
    @Published var viewedProfile: UserProfile? = nil

    // Data
    @Published var currentUser: UserProfile? = nil
    @Published var stats = DashboardStats(activeProjects: 0, teamMembers: 0, completedProjects: 0, newMatches: 0)
    @Published var projects: [Project] = []
    @Published var matchedDevelopers: [MatchedDeveloper] = []
    @Published var matchedProjects: [MatchedProject] = []
    @Published var teamDevelopers: [TeamDeveloper] = []
    @Published var conversations: [ChatConversation] = []
    @Published var activeConversation: ChatConversation? = nil
    @Published var activeMessages: [ChatMessage] = []
    @Published var notifications: [AppNotification] = []

    // UI Feedback
    @Published var applicationBanner: ApplicationBannerState? = nil
    @Published var isLoadingData: Bool = false

    init(service: SkillSyncServiceProtocol = APISkillSyncService()) {
        self.service = service
    }

    var unreadNotificationCount: Int {
        notifications.filter { !$0.isRead }.count
    }

    var ongoingProjects: [Project] {
        projects.filter { $0.status == .active }
    }

    var completedProjects: [Project] {
        projects.filter { $0.status == .completed }
    }

    var plannedProjects: [Project] {
        projects.filter { $0.status == .planned }
    }

    // MARK: - Auth Flows
    func login(email: String, password: String) async throws {
        let response = try await service.login(email: email, password: password)
        self.currentUser = response.user
        self.viewedProfile = nil
        await loadAllData()
        if response.user.hasCompletedProfile {
            route = .main
            selectedTab = .dashboard
        } else {
            route = .profileSetup
        }
    }

    func register(name: String, email: String, password: String) async throws {
        try await service.register(name: name, email: email, password: password)
    }

    func logout() {
        (service as? APISkillSyncService)?.setToken(nil)
        currentUser = nil
        viewedProfile = nil
        activeConversation = nil
        activeMessages = []
        selectedTab = .dashboard
        isChatListVisible = true
        route = .login
    }

    // MARK: - Data Loading
    func loadAllData() async {
        isLoadingData = true
        defer { isLoadingData = false }
        let userId = currentUser?.id ?? ""
        async let statsTask = service.fetchStatistics()
        async let projectsTask = service.fetchProjects()
        async let profileTask = service.fetchProfile(userId: userId)
        async let matchedDevsTask = service.fetchMatchedDevelopers()
        async let matchedProjsTask = service.fetchMatchedProjects()
        async let teamTask = service.fetchTeamDevelopers()
        async let convsTask = service.fetchConversations(userId: userId)
        async let notifsTask = service.fetchNotifications()

        if let s = try? await statsTask { self.stats = s }
        if let p = try? await projectsTask { self.projects = p }
        if let prof = try? await profileTask {
            if var existing = self.currentUser {
                existing.projects = prof.projects
                if !prof.title.isEmpty { existing.title = prof.title }
                if !prof.bio.isEmpty { existing.bio = prof.bio }
                if !prof.skills.isEmpty { existing.skills = prof.skills }
                self.currentUser = existing
            } else {
                self.currentUser = prof
            }
        }
        if let md = try? await matchedDevsTask { self.matchedDevelopers = md }
        if let mp = try? await matchedProjsTask { self.matchedProjects = mp }
        if let td = try? await teamTask { self.teamDevelopers = td }
        if let c = try? await convsTask { self.conversations = c }
        if let n = try? await notifsTask { self.notifications = n }
    }

    // MARK: - Profile Actions
    func saveProfile(title: String, experience: String, bio: String, skills: [String], isEditMode: Bool) async throws {
        guard var user = currentUser else { return }
        user.title = title
        user.experience = experience
        user.bio = bio
        user.skills = skills
        for skill in skills where user.skillLevels[skill] == nil {
            user.skillLevels[skill] = 75
        }

        let updated = isEditMode
            ? try await service.updateProfile(user)
            : try await service.completeProfile(user)
        currentUser = updated
        if viewedProfile?.id == updated.id {
            viewedProfile = updated
        }
        try? await service.refreshMatches()
        await loadAllData()
        if !isEditMode {
            route = .main
            selectedTab = .dashboard
        }
    }

    func openDeveloperProfile(_ profile: UserProfile) {
        viewedProfile = profile
        selectedTab = .profile
    }

    func openOwnProfile() {
        viewedProfile = nil
        selectedTab = .profile
    }

    // MARK: - Project Actions
    func createProject(
        name: String,
        description: String,
        techStack: [String],
        status: ProjectStatus,
        startDate: String,
        endDate: String
    ) async throws {
        let newProj = Project(
            id: UUID().uuidString,
            name: name,
            description: description,
            techStack: techStack,
            startDate: startDate,
            endDate: endDate,
            status: status,
            progress: status == .completed ? 100 : nil,
            teamMembers: currentUser.map { [TeamMemberSummary(id: $0.id, name: $0.name, role: "Owner")] } ?? [],
            imageName: "ecommerce_project",
            createdBy: currentUser?.id
        )
        _ = try await service.createProject(newProj)
        try? await service.refreshMatches()
        await loadAllData()
        if let u = try? await service.fetchProfile(userId: currentUser?.id ?? "") {
            currentUser = u
        }
    }

    func updateProjectStatus(projectId: String, status: ProjectStatus) async throws {
        _ = try await service.updateProjectStatus(projectId: projectId, status: status)
        await loadAllData()
    }

    // MARK: - Matching & Application Actions
    func applyToProject(project: MatchedProject, name: String, email: String, message: String) async {
        withAnimation { applicationBanner = .processing }
        do {
            let req = ApplicationRequest(
                projectId: project.project.id,
                name: name,
                email: email,
                message: message
            )
            try await service.applyToProject(req)
            await loadAllData()
            withAnimation { applicationBanner = .success("Application submitted successfully!") }
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            withAnimation {
                if case .success = applicationBanner { applicationBanner = nil }
            }
        } catch {
            withAnimation { applicationBanner = .error("Failed to submit application. Please try again.") }
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            withAnimation {
                if case .error = applicationBanner { applicationBanner = nil }
            }
        }
    }

    func connectWithDeveloper(_ dev: UserProfile) async {
        let senderId = currentUser?.id ?? ""
        do {
            let conv = try await service.getOrCreateConversation(senderId: senderId, receiver: dev)
            if let freshConvs = try? await service.fetchConversations(userId: senderId) {
                self.conversations = freshConvs
            }
            self.activeConversation = conv
            self.activeMessages = (try? await service.fetchMessages(conversationId: conv.id)) ?? []
            self.chatSubTab = .teamChat
            self.isChatListVisible = false
            self.selectedTab = .chat
        } catch {
            // Keep graceful state
        }
    }

    func connectWithTeamDeveloper(_ dev: TeamDeveloper) async {
        let profile = (try? await service.fetchProfile(userId: dev.userId)) ?? UserProfile(
            id: dev.userId,
            name: dev.name,
            email: "",
            title: dev.role,
            experience: "",
            bio: "",
            skills: [],
            imageName: dev.avatarName ?? "default_avatar",
            imageURL: dev.avatarURL,
            overallRating: 4.5,
            completionRate: 90,
            onTimeDeliveryRate: 90,
            communicationRating: 4.5,
            skillLevels: [:],
            projects: []
        )
        await connectWithDeveloper(profile)
    }

    // MARK: - Chat Actions
    func selectConversation(_ conversation: ChatConversation) async {
        activeConversation = conversation
        isChatListVisible = false
        activeMessages = (try? await service.fetchMessages(conversationId: conversation.id)) ?? []
    }

    func sendMessage(text: String) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let conv = activeConversation else { return }
        let senderId = currentUser?.id ?? ""

        // Optimistic update matching Team.jsx
        let optimistic = ChatMessage(
            id: "temp-\(UUID().uuidString)",
            conversationId: conv.id,
            senderId: senderId,
            text: trimmed,
            createdAt: Date()
        )
        activeMessages.append(optimistic)

        if let sent = try? await service.sendMessage(conversationId: conv.id, senderId: senderId, content: trimmed) {
            if let idx = activeMessages.firstIndex(where: { $0.id == optimistic.id }) {
                activeMessages[idx] = sent
            }
            if let convs = try? await service.fetchConversations(userId: senderId) {
                conversations = convs
            }
        }
    }

    // MARK: - Notification Actions
    func markNotificationAsRead(_ notification: AppNotification) async {
        guard !notification.isRead else { return }
        try? await service.markNotificationAsRead(id: notification.id)
        if let idx = notifications.firstIndex(where: { $0.id == notification.id }) {
            notifications[idx].isRead = true
        }
    }

    func acceptApplication(notification: AppNotification, role: String) async throws {
        try await service.acceptApplication(notificationId: notification.id, role: role)
        if let idx = notifications.firstIndex(where: { $0.id == notification.id }) {
            notifications[idx].isRead = true
            notifications[idx].acceptedRole = role
            if !notifications[idx].message.contains("Accepted as") {
                notifications[idx].message += " - Accepted as \(role)"
            }
        }
    }
}
