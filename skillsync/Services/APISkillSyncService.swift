import Foundation

/// Live URLSession client matching every endpoint and JSON schema in Reference_Backend.
/// Set `AppConstants.defaultAPIBaseURL` to your hosted backend URL and `AppConstants.useLiveBackend = true` to enable.
final class APISkillSyncService: SkillSyncServiceProtocol {
    private var baseURL: String
    private var authToken: String?
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    init(
        baseURL: String = AppConstants.defaultAPIBaseURL,
        authToken: String? = UserDefaults.standard.string(forKey: "skillsync_jwt_token"),
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        self.authToken = authToken
        self.session = session

        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let str = try container.decode(String.self)
            if let date = DateHelpers.parseDate(str) {
                return date
            }
            return Date()
        }
        self.decoder = dec
        self.encoder = JSONEncoder()
    }

    func setToken(_ token: String?) {
        self.authToken = token
        if let token = token {
            UserDefaults.standard.set(token, forKey: "skillsync_jwt_token")
        } else {
            UserDefaults.standard.removeObject(forKey: "skillsync_jwt_token")
        }
    }

    func setBaseURL(_ url: String) {
        self.baseURL = url.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }

    // MARK: - Request Helper
    private func perform<T: Decodable>(
        path: String,
        method: String = "GET",
        body: Encodable? = nil
    ) async throws -> T {
        guard let url = URL(string: "\(baseURL)\(path)") else {
            throw APIError.invalidURL
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = authToken, !token.isEmpty {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body = body {
            request.httpBody = try encoder.encode(AnyEncodable(body))
        }

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw APIError.serverError("Invalid server response")
        }

        if !(200...299).contains(http.statusCode) {
            if http.statusCode == 401 {
                throw APIError.unauthorized
            }
            if let errObj = try? decoder.decode(BackendErrorResponse.self, from: data),
               let msg = errObj.message ?? errObj.error {
                throw APIError.serverError(msg)
            }
            throw APIError.serverError("Server returned status \(http.statusCode)")
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError
        }
    }

    // MARK: - Authentication
    func login(email: String, password: String) async throws -> AuthResponse {
        struct LoginBody: Encodable { let email: String; let password: String }
        struct LoginResp: Decodable { let token: String; let user: BackendUserDTO }

        let resp: LoginResp = try await perform(
            path: "/auth/login",
            method: "POST",
            body: LoginBody(email: email, password: password)
        )
        setToken(resp.token)
        return AuthResponse(token: resp.token, user: resp.user.toDomain())
    }

    func register(name: String, email: String, password: String) async throws {
        struct SignupBody: Encodable { let name: String; let email: String; let password: String }
        let _: BackendMessageResponse = try await perform(
            path: "/auth/signup",
            method: "POST",
            body: SignupBody(name: name, email: email, password: password)
        )
    }

    // MARK: - Profile
    func fetchProfile(userId: String) async throws -> UserProfile {
        struct ProfileResp: Decodable { let data: BackendUserDTO }
        let resp: ProfileResp = try await perform(path: "/profile/\(userId)")
        return resp.data.toDomain()
    }

    func completeProfile(_ profile: UserProfile) async throws -> UserProfile {
        struct Body: Encodable {
            let userId: String; let title: String; let experience: String
            let bio: String; let skills: [String]
        }
        struct Resp: Decodable {
            struct DataObj: Decodable { let updated: BackendUserDTO? }
            let data: DataObj?
        }
        let resp: Resp = try await perform(
            path: "/completeprofile",
            method: "PUT",
            body: Body(
                userId: profile.id,
                title: profile.title,
                experience: profile.experience,
                bio: profile.bio,
                skills: profile.skills
            )
        )
        return resp.data?.updated?.toDomain() ?? profile
    }

    func updateProfile(_ profile: UserProfile) async throws -> UserProfile {
        struct Body: Encodable {
            let title: String; let experience: String; let bio: String; let skills: [String]
        }
        struct Resp: Decodable { let data: BackendUserDTO }
        let resp: Resp = try await perform(
            path: "/profile/\(profile.id)",
            method: "PUT",
            body: Body(title: profile.title, experience: profile.experience, bio: profile.bio, skills: profile.skills)
        )
        return resp.data.toDomain()
    }

    // MARK: - Dashboard & Projects
    func fetchStatistics() async throws -> DashboardStats {
        try await perform(path: "/statistics")
    }

    func fetchProjects() async throws -> [Project] {
        struct Resp: Decodable { let projects: [BackendProjectDTO]? }
        let resp: Resp = try await perform(path: "/projects")
        return (resp.projects ?? []).map { $0.toDomain() }
    }

    func createProject(_ project: Project) async throws -> Project {
        struct Body: Encodable {
            let name: String; let description: String; let techStack: [String]
            let startDate: String?; let endDate: String?; let status: String
        }
        struct Resp: Decodable { let project: BackendProjectDTO }
        let resp: Resp = try await perform(
            path: "/createproject",
            method: "POST",
            body: Body(
                name: project.name,
                description: project.description,
                techStack: project.techStack,
                startDate: project.startDate,
                endDate: project.endDate,
                status: project.status.rawValue
            )
        )
        return resp.project.toDomain()
    }

    func updateProjectStatus(projectId: String, status: ProjectStatus) async throws -> Project {
        struct Body: Encodable { let status: String }
        struct Resp: Decodable { let project: BackendProjectDTO }
        let resp: Resp = try await perform(
            path: "/status/\(projectId)",
            method: "PUT",
            body: Body(status: status.rawValue)
        )
        return resp.project.toDomain()
    }

    // MARK: - Matching & Team
    func fetchMatchedDevelopers() async throws -> [MatchedDeveloper] {
        struct Resp: Decodable { let dev: [BackendMatchedDevDTO]? }
        let resp: Resp = try await perform(path: "/ai-matched-devs")
        return (resp.dev ?? []).map { $0.toDomain() }
    }

    func fetchMatchedProjects() async throws -> [MatchedProject] {
        struct Resp: Decodable { let projects: [BackendMatchedProjectDTO]? }
        let resp: Resp = try await perform(path: "/ai-matched-projects")
        return (resp.projects ?? []).map { $0.toDomain() }
    }

    func fetchTeamDevelopers() async throws -> [TeamDeveloper] {
        struct DevEntry: Decodable {
            let userId: String; let name: String; let role: String?
        }
        struct ProjectGroup: Decodable {
            let projectId: String; let projectName: String; let developers: [DevEntry]?
        }
        struct Resp: Decodable { let data: [ProjectGroup]? }

        let resp: Resp = try await perform(path: "/developers")
        return (resp.data ?? []).flatMap { group in
            (group.developers ?? []).map { dev in
                TeamDeveloper(
                    id: "\(group.projectId)-\(dev.userId)",
                    userId: dev.userId,
                    name: dev.name,
                    role: dev.role ?? "Developer",
                    projectName: group.projectName,
                    projectId: group.projectId,
                    status: "Active",
                    avatarName: "default_avatar",
                    avatarURL: nil
                )
            }
        }
    }

    func applyToProject(_ request: ApplicationRequest) async throws {
        let _: BackendMessageResponse = try await perform(
            path: "/applications/apply",
            method: "POST",
            body: request
        )
    }

    func refreshMatches() async throws {
        let _: BackendMessageResponse = try await perform(
            path: "/matches/refresh",
            method: "POST"
        )
    }

    // MARK: - Chat
    func fetchConversations(userId: String) async throws -> [ChatConversation] {
        let list: [BackendConversationDTO] = try await perform(path: "/conversations/\(userId)")
        return list.map { $0.toDomain(currentUserId: userId) }
    }

    func getOrCreateConversation(senderId: String, receiver: UserProfile) async throws -> ChatConversation {
        struct Body: Encodable { let senderId: String; let receiverId: String }
        let conv: BackendConversationDTO = try await perform(
            path: "/conversation",
            method: "POST",
            body: Body(senderId: senderId, receiverId: receiver.id)
        )
        return ChatConversation(
            id: conv.id,
            participantId: receiver.id,
            participantName: receiver.name,
            participantRole: receiver.title,
            avatarName: receiver.imageName ?? "default_avatar",
            avatarURL: receiver.imageURL,
            lastMessage: "No messages yet",
            updatedAt: conv.updatedAt ?? Date()
        )
    }

    func fetchMessages(conversationId: String) async throws -> [ChatMessage] {
        let list: [BackendMessageDTO] = try await perform(path: "/messages/\(conversationId)")
        return list.map { $0.toDomain() }
    }

    func sendMessage(conversationId: String, senderId: String, content: String) async throws -> ChatMessage {
        struct Body: Encodable { let conversationId: String; let senderId: String; let content: String }
        let msg: BackendMessageDTO = try await perform(
            path: "/message",
            method: "POST",
            body: Body(conversationId: conversationId, senderId: senderId, content: content)
        )
        return msg.toDomain()
    }

    // MARK: - Notifications
    func fetchNotifications() async throws -> [AppNotification] {
        struct Resp: Decodable { let notifications: [BackendNotificationDTO]? }
        let resp: Resp = try await perform(path: "/notifications")
        return (resp.notifications ?? []).map { $0.toDomain() }
    }

    func markNotificationAsRead(id: String) async throws {
        let _: BackendMessageResponse = try await perform(
            path: "/notifications/\(id)/read",
            method: "PUT"
        )
    }

    func acceptApplication(notificationId: String, role: String) async throws {
        struct Body: Encodable { let status: String; let role: String }
        let _: BackendMessageResponse = try await perform(
            path: "/applications/\(notificationId)/status",
            method: "PATCH",
            body: Body(status: "accepted", role: role)
        )
    }
}

// MARK: - Backend DTOs
private struct AnyEncodable: Encodable {
    private let encodeClosure: (Encoder) throws -> Void
    init(_ wrapped: Encodable) {
        self.encodeClosure = { try wrapped.encode(to: $0) }
    }
    func encode(to encoder: Encoder) throws { try encodeClosure(encoder) }
}

private struct BackendErrorResponse: Decodable {
    let message: String?
    let error: String?
}

private struct BackendMessageResponse: Decodable {
    let message: String?
    let success: Bool?
}

private struct BackendUserDTO: Decodable {
    enum ProjectItem: Decodable {
        case id(String)
        case populated(BackendProjectDTO)

        init(from decoder: Decoder) throws {
            if let str = try? decoder.singleValueContainer().decode(String.self) {
                self = .id(str)
            } else {
                let dto = try BackendProjectDTO(from: decoder)
                self = .populated(dto)
            }
        }
    }

    enum FlexibleString: Decodable {
        case string(String)
        case int(Int)
        case double(Double)

        init(from decoder: Decoder) throws {
            let c = try decoder.singleValueContainer()
            if let s = try? c.decode(String.self) {
                self = .string(s)
            } else if let i = try? c.decode(Int.self) {
                self = .int(i)
            } else if let d = try? c.decode(Double.self) {
                self = .double(d)
            } else {
                self = .string("")
            }
        }

        var value: String {
            switch self {
            case .string(let s): return s
            case .int(let i): return "\(i)"
            case .double(let d): return "\(d)"
            }
        }
    }

    let _id: String
    let name: String?
    let email: String?
    let title: String?
    let experience: FlexibleString?
    let bio: String?
    let skills: [String]?
    let image: String?
    let projects: [ProjectItem]?

    func toDomain() -> UserProfile {
        let domainProjects: [Project] = (projects ?? []).compactMap { item in
            if case .populated(let dto) = item {
                return dto.toDomain()
            }
            return nil
        }

        return UserProfile(
            id: _id,
            name: name ?? "User",
            email: email ?? "",
            title: title ?? "",
            experience: experience?.value ?? "",
            bio: bio ?? "",
            skills: skills ?? [],
            imageName: "default_avatar",
            imageURL: image,
            overallRating: 4.8,
            completionRate: 95,
            onTimeDeliveryRate: 95,
            communicationRating: 4.7,
            skillLevels: [:],
            projects: domainProjects
        )
    }
}

private struct BackendProjectDTO: Decodable {
    let _id: String
    let name: String?
    let description: String?
    let techStack: [String]?
    let startDate: String?
    let endDate: String?
    let status: String?
    let progress: Int?
    let image: String?
    let createdById: String?

    func toDomain() -> Project {
        Project(
            id: _id,
            name: name ?? "Untitled Project",
            description: description ?? "",
            techStack: techStack ?? [],
            startDate: startDate,
            endDate: endDate,
            status: ProjectStatus(rawValue: (status ?? "planned").lowercased()) ?? .planned,
            progress: progress,
            teamMembers: [],
            imageName: "ecommerce_project",
            imageURL: image,
            createdBy: createdById
        )
    }
}

private struct BackendMatchedDevDTO: Decodable {
    let _id: String
    let matchedUserId: BackendUserDTO?
    let matchPercentage: Int?
    let sourceProjectId: BackendProjectDTO?
    let aiReasoning: String?

    func toDomain() -> MatchedDeveloper {
        let dev = matchedUserId?.toDomain() ?? UserProfile(
            id: _id, name: "Developer", email: "", title: "Developer",
            experience: "", bio: "", skills: [], imageName: "default_avatar",
            overallRating: 4.8, completionRate: 95, onTimeDeliveryRate: 95,
            communicationRating: 4.7, skillLevels: [:], projects: []
        )
        return MatchedDeveloper(
            id: _id,
            developer: dev,
            matchPercentage: matchPercentage ?? 0,
            sourceProject: sourceProjectId?.toDomain(),
            aiReasoning: aiReasoning ?? ""
        )
    }
}

private struct BackendMatchedProjectDTO: Decodable {
    let _id: String
    let matchedProjectId: BackendProjectDTO?
    let matchPercentage: Int?
    let aiReasoning: String?

    func toDomain() -> MatchedProject {
        let proj = matchedProjectId?.toDomain() ?? Project(
            id: _id, name: "Project", description: "", techStack: [],
            status: .planned, teamMembers: [], imageName: "ecommerce_project"
        )
        return MatchedProject(
            id: _id,
            project: proj,
            matchPercentage: matchPercentage ?? 0,
            aiReasoning: aiReasoning ?? ""
        )
    }
}

private struct BackendConversationDTO: Decodable {
    struct Participant: Decodable {
        let _id: String; let name: String?; let role: String?; let dp: String?
    }
    struct LastMsg: Decodable {
        let content: String?
    }
    let _id: String
    let participants: [Participant]?
    let lastMessage: LastMsg?
    let updatedAt: Date?

    var id: String { _id }

    func toDomain(currentUserId: String) -> ChatConversation {
        let other = participants?.first(where: { $0._id != currentUserId }) ?? participants?.first
        return ChatConversation(
            id: _id,
            participantId: other?._id ?? "",
            participantName: other?.name ?? "Unknown",
            participantRole: other?.role ?? "User",
            avatarName: "default_avatar",
            avatarURL: other?.dp,
            lastMessage: lastMessage?.content ?? "No messages yet",
            updatedAt: updatedAt ?? Date()
        )
    }
}

private struct BackendMessageDTO: Decodable {
    enum SenderField: Decodable {
        case id(String)
        case populated(String)

        init(from decoder: Decoder) throws {
            if let str = try? decoder.singleValueContainer().decode(String.self) {
                self = .id(str)
            } else {
                struct Obj: Decodable { let _id: String }
                let obj = try Obj(from: decoder)
                self = .populated(obj._id)
            }
        }

        var value: String {
            switch self {
            case .id(let s), .populated(let s): return s
            }
        }
    }

    let _id: String
    let conversationId: String
    let sender: SenderField
    let content: String
    let createdAt: Date?

    func toDomain() -> ChatMessage {
        ChatMessage(
            id: _id,
            conversationId: conversationId,
            senderId: sender.value,
            text: content,
            createdAt: createdAt ?? Date()
        )
    }
}

private struct BackendNotificationDTO: Decodable {
    let _id: String
    let title: String?
    let message: String?
    let type: String?
    let relatedId: String?
    let isRead: Bool?
    let createdAt: Date?

    func toDomain() -> AppNotification {
        AppNotification(
            id: _id,
            title: title ?? "Notification",
            message: message ?? "",
            type: NotificationType(rawValue: type ?? "all") ?? .all,
            relatedId: relatedId,
            isRead: isRead ?? false,
            createdAt: createdAt ?? Date()
        )
    }
}
