import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var appState: AppState

    @State private var showCreateProject: Bool = false
    @State private var showConnectionRequest: MatchedDeveloper? = nil
    @State private var selectedProjectDetail: MatchedProject? = nil

    var body: some View {
        ZStack {
            SkillSyncTheme.bg100.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    headerSection
                    statsCardsSection
                    myProjectsSection
                    aiMatchedDevelopersSection
                    aiMatchedProjectsSection
                    myDevelopersSection
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 28)
            }

            if showCreateProject {
                CreateProjectModal(onClose: {
                    withAnimation { showCreateProject = false }
                })
            }

            if let match = showConnectionRequest {
                connectionRequestModal(for: match)
            }

            if let matchedProject = selectedProjectDetail {
                projectDetailModal(for: matchedProject)
            }
        }
    }

    // MARK: - Header (Dashboard.jsx)
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Hi \(appState.currentUser?.name ?? "Developer") 👋")
                    .font(SkillSyncTheme.font(24, weight: .semibold))
                    .foregroundStyle(SkillSyncTheme.text100)
                    .lineLimit(1)
                Spacer()
                Button {
                    appState.logout()
                } label: {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(SkillSyncTheme.primary300)
                        .padding(9)
                        .background(SkillSyncTheme.bg200)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(SkillSyncTheme.primary100, lineWidth: 1.5)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Logout")
            }

            HStack(spacing: 14) {
                Button {
                    withAnimation { showCreateProject = true }
                } label: {
                    Text("+ New Project")
                        .font(SkillSyncTheme.font(15, weight: .medium))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(SkillSyncTheme.bg300)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)

                Button {
                    appState.matchesSubTab = .talent
                    appState.selectedTab = .matches
                } label: {
                    Text("Find Developers")
                        .font(SkillSyncTheme.font(15, weight: .medium))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(SkillSyncTheme.bg100)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(SkillSyncTheme.primary100, lineWidth: 3)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Count Cards (Dashboard.jsx)
    private var statsCardsSection: some View {
        let items: [(String, Int, String)] = [
            ("Active Project", appState.stats.activeProjects, "icon_active"),
            ("Team Members", appState.stats.teamMembers, "icon_group"),
            ("Completed Project", appState.stats.completedProjects, "icon_completed"),
            ("New Matches", appState.stats.newMatches, "icon_matches"),
        ]

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(item.0)
                                .font(SkillSyncTheme.font(16, weight: .regular))
                                .foregroundStyle(SkillSyncTheme.text100)
                            Text("\(item.1)")
                                .font(SkillSyncTheme.font(24, weight: .bold))
                                .foregroundStyle(SkillSyncTheme.text100)
                        }
                        Spacer(minLength: 20)
                        Image(item.2)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 56, height: 56)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 22)
                    .frame(width: 265, height: 118)
                    .background(SkillSyncTheme.statCardGradient)
                    .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                }
            }
            .padding(.vertical, 4)
        }
    }

    // MARK: - Section Header Helper
    private func sectionHeader(title: String, action: @escaping () -> Void) -> some View {
        HStack {
            Text(title)
                .font(SkillSyncTheme.font(19, weight: .semibold))
                .foregroundStyle(SkillSyncTheme.text100)
            Spacer()
            Button(action: action) {
                Text("View All")
                    .font(SkillSyncTheme.font(13, weight: .medium))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(SkillSyncTheme.bg200)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - My Projects (MyProject.jsx)
    private var myProjectsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(title: "My Projects") {
                appState.projectsSubTab = .ongoing
                appState.selectedTab = .projects
            }

            if appState.projects.isEmpty {
                emptyStateText("No projects available")
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(appState.projects) { project in
                            let progress = project.computedProgress
                            VStack(alignment: .leading, spacing: 14) {
                                HStack {
                                    StatusBadgeView(text: project.status.rawValue)
                                    Spacer()
                                    Text("Due : \(project.displayDueDate)")
                                        .font(SkillSyncTheme.font(13))
                                        .foregroundStyle(SkillSyncTheme.text200)
                                }

                                Text(project.name)
                                    .font(SkillSyncTheme.font(18, weight: .semibold))
                                    .foregroundStyle(SkillSyncTheme.text100)
                                    .lineLimit(1)

                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text("Due Date")
                                            .font(SkillSyncTheme.font(14))
                                            .foregroundStyle(SkillSyncTheme.text200)
                                        Spacer()
                                        Text("\(progress)%")
                                            .font(SkillSyncTheme.font(14, weight: .medium))
                                            .foregroundStyle(SkillSyncTheme.text100)
                                    }

                                    GeometryReader { geo in
                                        ZStack(alignment: .leading) {
                                            Capsule()
                                                .fill(Color.white)
                                                .frame(height: 6)
                                            Capsule()
                                                .fill(SkillSyncTheme.accent100)
                                                .frame(width: geo.size.width * CGFloat(progress) / 100.0, height: 6)
                                        }
                                    }
                                    .frame(height: 6)
                                }
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 16)
                            .frame(width: 300)
                            .skillSyncCard(borderColor: SkillSyncTheme.primary100.opacity(0.92), borderWidth: 3)
                            .onTapGesture {
                                appState.selectedTab = .projects
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }

    // MARK: - AI-Matched Developers (AiMatchedDeveloper.jsx)
    private var aiMatchedDevelopersSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(title: "AI-Matched Developers") {
                appState.matchesSubTab = .talent
                appState.selectedTab = .matches
            }

            if appState.matchedDevelopers.isEmpty {
                emptyStateText("No matched developers")
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(appState.matchedDevelopers) { match in
                            VStack(alignment: .leading, spacing: 16) {
                                HStack(alignment: .center, spacing: 12) {
                                    ZStack(alignment: .bottomTrailing) {
                                        AvatarView(
                                            name: match.developer.name,
                                            imageName: match.developer.imageName,
                                            size: 68
                                        )
                                        Text("\(match.matchPercentage)%")
                                            .font(SkillSyncTheme.font(11, weight: .semibold))
                                            .foregroundStyle(.white)
                                            .frame(width: 36, height: 36)
                                            .background(SkillSyncTheme.bg100)
                                            .clipShape(Circle())
                                            .overlay(
                                                Circle().stroke(SkillSyncTheme.primary100, lineWidth: 1.5)
                                            )
                                            .offset(x: 6, y: 4)
                                    }
                                    .padding(.trailing, 4)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(match.developer.name)
                                            .font(SkillSyncTheme.font(18, weight: .medium))
                                            .foregroundStyle(SkillSyncTheme.text100)
                                            .lineLimit(1)
                                        Text(match.developer.title)
                                            .font(SkillSyncTheme.font(13))
                                            .foregroundStyle(SkillSyncTheme.text200)
                                            .lineLimit(1)
                                        ScrollView(.horizontal, showsIndicators: false) {
                                            HStack(spacing: 6) {
                                                ForEach(match.developer.skills, id: \.self) { skill in
                                                    SkillChipView(title: skill)
                                                }
                                            }
                                        }
                                        .padding(.top, 2)
                                    }
                                }

                                HStack(spacing: 10) {
                                    Button {
                                        withAnimation { showConnectionRequest = match }
                                    } label: {
                                        Text("Connect")
                                            .font(SkillSyncTheme.font(14, weight: .medium))
                                            .foregroundStyle(.white)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(SkillSyncTheme.bg100)
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    }
                                    .buttonStyle(.plain)

                                    Button {
                                        appState.openDeveloperProfile(match.developer)
                                    } label: {
                                        Text("View Profile")
                                            .font(SkillSyncTheme.font(14, weight: .medium))
                                            .foregroundStyle(.white)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(SkillSyncTheme.bg300)
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 18)
                            .padding(.vertical, 16)
                            .frame(width: 318)
                            .skillSyncCard(borderColor: SkillSyncTheme.primary100.opacity(0.98), borderWidth: 3)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }

    // MARK: - AI-Matched Projects (AiMatchedProject.jsx)
    private var aiMatchedProjectsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(title: "AI-Matched Projects") {
                appState.matchesSubTab = .insights
                appState.selectedTab = .matches
            }

            if appState.matchedProjects.isEmpty {
                emptyStateText("No matched projects")
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(appState.matchedProjects) { match in
                            VStack(alignment: .leading, spacing: 12) {
                                Image(match.project.imageName ?? "ecommerce_project")
                                    .resizable()
                                    .scaledToFill()
                                    .frame(height: 155)
                                    .frame(maxWidth: .infinity)
                                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                                HStack {
                                    Text(match.project.name)
                                        .font(SkillSyncTheme.font(17, weight: .semibold))
                                        .foregroundStyle(SkillSyncTheme.text100)
                                        .lineLimit(1)
                                    Spacer()
                                    Text("\(match.matchPercentage)% Match")
                                        .font(SkillSyncTheme.font(12, weight: .medium))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(SkillSyncTheme.bg100)
                                        .clipShape(Capsule())
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Description")
                                        .font(SkillSyncTheme.font(14, weight: .medium))
                                        .foregroundStyle(SkillSyncTheme.text100)
                                    Text(match.project.description)
                                        .font(SkillSyncTheme.font(13))
                                        .foregroundStyle(SkillSyncTheme.primary300)
                                        .lineLimit(2)
                                }

                                HStack(spacing: 10) {
                                    Button {
                                        let user = appState.currentUser
                                        Task {
                                            await appState.applyToProject(
                                                project: match,
                                                name: user?.name ?? "",
                                                email: user?.email ?? "",
                                                message: user?.bio ?? "Interested in contributing to \(match.project.name)."
                                            )
                                        }
                                    } label: {
                                        Text("Apply")
                                            .font(SkillSyncTheme.font(14, weight: .medium))
                                            .foregroundStyle(.white)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(SkillSyncTheme.bg100)
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    }
                                    .buttonStyle(.plain)

                                    Button {
                                        withAnimation { selectedProjectDetail = match }
                                    } label: {
                                        Text("Details")
                                            .font(SkillSyncTheme.font(14, weight: .medium))
                                            .foregroundStyle(.white)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(SkillSyncTheme.bg300)
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(14)
                            .frame(width: 300)
                            .skillSyncCard(borderColor: SkillSyncTheme.primary100.opacity(0.95), borderWidth: 3, cornerRadius: 24)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }

    // MARK: - My Developers Table (MyDeveloper.jsx)
    private var myDevelopersSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(title: "My Developers") {
                appState.matchesSubTab = .talent
                appState.selectedTab = .matches
            }

            ScrollView(.horizontal, showsIndicators: false) {
                VStack(spacing: 0) {
                    // Header row
                    HStack(spacing: 16) {
                        Text("Developer").frame(width: 170, alignment: .leading)
                        Text("Role").frame(width: 145, alignment: .leading)
                        Text("Project").frame(width: 165, alignment: .leading)
                        Text("Status").frame(width: 85, alignment: .leading)
                        Text("Action").frame(width: 110, alignment: .center)
                    }
                    .font(SkillSyncTheme.font(14, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .overlay(alignment: .bottom) {
                        Rectangle().fill(SkillSyncTheme.primary100).frame(height: 2)
                    }

                    if appState.teamDevelopers.isEmpty {
                        Text("No developers available")
                            .font(SkillSyncTheme.font(14))
                            .foregroundStyle(SkillSyncTheme.text200)
                            .padding(20)
                    } else {
                        ForEach(Array(appState.teamDevelopers.enumerated()), id: \.element.id) { index, dev in
                            HStack(spacing: 16) {
                                HStack(spacing: 10) {
                                    AvatarView(name: dev.name, imageName: dev.avatarName, size: 36)
                                    Text(dev.name)
                                        .font(SkillSyncTheme.font(14, weight: .semibold))
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                }
                                .frame(width: 170, alignment: .leading)

                                Text(dev.role)
                                    .font(SkillSyncTheme.font(14))
                                    .foregroundStyle(SkillSyncTheme.text200)
                                    .frame(width: 145, alignment: .leading)
                                    .lineLimit(1)

                                Text(dev.projectName)
                                    .font(SkillSyncTheme.font(14))
                                    .foregroundStyle(SkillSyncTheme.text200)
                                    .frame(width: 165, alignment: .leading)
                                    .lineLimit(1)

                                StatusBadgeView(text: dev.status)
                                    .frame(width: 85, alignment: .leading)

                                Button {
                                    Task { await appState.connectWithTeamDeveloper(dev) }
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: "message.fill")
                                            .font(.system(size: 13))
                                        Text("Message")
                                            .font(SkillSyncTheme.font(13, weight: .medium))
                                    }
                                    .foregroundStyle(SkillSyncTheme.accent200)
                                }
                                .buttonStyle(.plain)
                                .frame(width: 110, alignment: .center)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .overlay(alignment: .bottom) {
                                if index < appState.teamDevelopers.count - 1 {
                                    Rectangle().fill(SkillSyncTheme.primary100).frame(height: 2)
                                }
                            }
                        }
                    }
                }
                .background(SkillSyncTheme.bg200)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(SkillSyncTheme.primary100, lineWidth: 3)
                )
            }
        }
    }

    private func emptyStateText(_ text: String) -> some View {
        Text(text)
            .font(SkillSyncTheme.font(14))
            .foregroundStyle(SkillSyncTheme.primary300.opacity(0.8))
            .padding(.vertical, 12)
    }

    // MARK: - Connection Request Popup (AiMatchedDeveloper.jsx)
    private func connectionRequestModal(for match: MatchedDeveloper) -> some View {
        ModalOverlayView(onDismiss: { withAnimation { showConnectionRequest = nil } }) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Connection Request")
                    .font(SkillSyncTheme.font(24, weight: .semibold))
                    .foregroundStyle(SkillSyncTheme.primary300)
                Text("Please review the request details")
                    .font(SkillSyncTheme.font(14))
                    .foregroundStyle(SkillSyncTheme.text200)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Project:")
                        .font(SkillSyncTheme.font(14, weight: .semibold))
                        .foregroundStyle(SkillSyncTheme.text100)
                    Text(match.sourceProject?.name ?? "Scorix")
                        .font(SkillSyncTheme.font(14))
                        .foregroundStyle(SkillSyncTheme.accent200)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Reason:")
                        .font(SkillSyncTheme.font(14, weight: .semibold))
                        .foregroundStyle(SkillSyncTheme.text100)
                    Text(match.connectionReason ?? match.aiReasoning)
                        .font(SkillSyncTheme.font(14))
                        .foregroundStyle(SkillSyncTheme.primary300)
                }

                HStack {
                    Button {
                        withAnimation { showConnectionRequest = nil }
                    } label: {
                        Text("Decline")
                            .font(SkillSyncTheme.font(14, weight: .medium))
                            .foregroundStyle(SkillSyncTheme.primary300)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(SkillSyncTheme.primary200, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Button {
                        withAnimation { showConnectionRequest = nil }
                        Task { await appState.connectWithDeveloper(match.developer) }
                    } label: {
                        Text("Accept")
                            .font(SkillSyncTheme.font(14, weight: .semibold))
                            .foregroundStyle(SkillSyncTheme.text100)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 12)
                            .background(SkillSyncTheme.primaryGradient)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 8)
            }
        }
    }

    // MARK: - Project Detail Popup (AiMatchedProject.jsx)
    private func projectDetailModal(for match: MatchedProject) -> some View {
        ModalOverlayView(onDismiss: { withAnimation { selectedProjectDetail = nil } }) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Project Details")
                        .font(SkillSyncTheme.font(22, weight: .semibold))
                        .foregroundStyle(SkillSyncTheme.accent200)
                    Spacer()
                    Button {
                        withAnimation { selectedProjectDetail = nil }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(SkillSyncTheme.mutedText)
                    }
                    .buttonStyle(.plain)
                }
                Divider().overlay(SkillSyncTheme.primary100)

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text(match.project.name)
                                .font(SkillSyncTheme.font(20, weight: .semibold))
                                .foregroundStyle(SkillSyncTheme.accent200)
                            Spacer()
                            Text("Match: \(match.matchPercentage)%")
                                .font(SkillSyncTheme.font(15, weight: .bold))
                                .foregroundStyle(SkillSyncTheme.primary300)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Description")
                                .font(SkillSyncTheme.font(15, weight: .semibold))
                                .foregroundStyle(SkillSyncTheme.accent200)
                            Text(match.project.description)
                                .font(SkillSyncTheme.font(14))
                                .foregroundStyle(SkillSyncTheme.primary300)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Tech Stack")
                                .font(SkillSyncTheme.font(15, weight: .semibold))
                                .foregroundStyle(SkillSyncTheme.accent200)
                            FlowLayout(spacing: 8) {
                                ForEach(match.project.techStack, id: \.self) { tech in
                                    SkillChipView(title: tech)
                                }
                            }
                        }

                        if !match.aiReasoning.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Why this match?")
                                    .font(SkillSyncTheme.font(15, weight: .semibold))
                                    .foregroundStyle(SkillSyncTheme.accent200)
                                Text("💡 \(match.aiReasoning)")
                                    .font(SkillSyncTheme.font(14))
                                    .italic()
                                    .foregroundStyle(SkillSyncTheme.primary300)
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(SkillSyncTheme.bg100)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(alignment: .leading) {
                                Rectangle()
                                    .fill(SkillSyncTheme.accent200)
                                    .frame(width: 3)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                .frame(maxHeight: 340)

                Divider().overlay(SkillSyncTheme.primary100)
                HStack(spacing: 12) {
                    Spacer()
                    Button {
                        withAnimation { selectedProjectDetail = nil }
                    } label: {
                        Text("Close")
                            .font(SkillSyncTheme.font(14, weight: .medium))
                            .foregroundStyle(SkillSyncTheme.accent200)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(SkillSyncTheme.bg100)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(SkillSyncTheme.primary100, lineWidth: 2)
                            )
                    }
                    .buttonStyle(.plain)

                    Button {
                        let user = appState.currentUser
                        withAnimation { selectedProjectDetail = nil }
                        Task {
                            await appState.applyToProject(
                                project: match,
                                name: user?.name ?? "",
                                email: user?.email ?? "",
                                message: user?.bio ?? "Interested in contributing to \(match.project.name)."
                            )
                        }
                    } label: {
                        Text("Apply Now")
                            .font(SkillSyncTheme.font(14, weight: .medium))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(SkillSyncTheme.bg300)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
