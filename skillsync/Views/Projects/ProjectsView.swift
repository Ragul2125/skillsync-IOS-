import SwiftUI

struct ProjectsView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedProject: Project? = nil
    @State private var isEditingStatus: Bool = false
    @State private var editedStatus: ProjectStatus = .active

    private var currentProjects: [Project] {
        switch appState.projectsSubTab {
        case .ongoing: return appState.ongoingProjects
        case .completed: return appState.completedProjects
        case .planned: return appState.plannedProjects
        }
    }

    private var dateLabel: String {
        appState.projectsSubTab == .completed ? "Completed" : "Due"
    }

    var body: some View {
        ZStack {
            SkillSyncTheme.bg100.ignoresSafeArea()

            VStack(spacing: 0) {
                UnderlineTabBar(
                    titles: ProjectsSubTab.allCases.map(\.title),
                    selectedIndex: Binding(
                        get: { appState.projectsSubTab.rawValue },
                        set: { appState.projectsSubTab = ProjectsSubTab(rawValue: $0) ?? .ongoing }
                    )
                )

                Divider()
                    .overlay(SkillSyncTheme.primary100)

                ScrollView(showsIndicators: false) {
                    if currentProjects.isEmpty {
                        Text("No projects in this category.")
                            .font(SkillSyncTheme.font(14))
                            .foregroundStyle(SkillSyncTheme.text200)
                            .padding(32)
                    } else {
                        LazyVStack(spacing: 14) {
                            ForEach(currentProjects) { project in
                                projectCard(project)
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(SkillSyncTheme.bg200)
            .clipShape(RoundedRectangle(cornerRadius: SkillSyncTheme.containerCornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: SkillSyncTheme.containerCornerRadius, style: .continuous)
                    .stroke(SkillSyncTheme.primary100, lineWidth: 1.5)
            )
            .padding(.horizontal, 14)
            .padding(.vertical, 10)

            if let project = selectedProject {
                projectDetailsModal(project)
            }
        }
    }

    private func projectCard(_ project: Project) -> some View {
        Button {
            editedStatus = project.status
            isEditingStatus = false
            withAnimation { selectedProject = project }
        } label: {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(project.name)
                            .font(SkillSyncTheme.font(18, weight: .semibold))
                            .foregroundStyle(SkillSyncTheme.text100)
                            .multilineTextAlignment(.leading)
                        Text("\(dateLabel) : \(project.displayDueDate)")
                            .font(SkillSyncTheme.font(14))
                            .foregroundStyle(SkillSyncTheme.text200)
                    }
                    Spacer()
                    RoundProgressView(value: project.computedProgress, size: 52)
                }

                HStack(spacing: 8) {
                    Image(systemName: "person.3.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(SkillSyncTheme.primary300)
                    Text("\(project.teamMembers.count) Team Members")
                        .font(SkillSyncTheme.font(15))
                        .foregroundStyle(SkillSyncTheme.text100)
                }
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .skillSyncCard(background: SkillSyncTheme.bg100, borderColor: SkillSyncTheme.primary100, borderWidth: 2, cornerRadius: 20)
        }
        .buttonStyle(.plain)
    }

    private func projectDetailsModal(_ project: Project) -> some View {
        ModalOverlayView(onDismiss: { withAnimation { selectedProject = nil } }) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Project Details")
                            .font(SkillSyncTheme.font(24, weight: .semibold))
                            .foregroundStyle(SkillSyncTheme.primary300)
                        Text("Overview of selected project")
                            .font(SkillSyncTheme.font(14))
                            .foregroundStyle(SkillSyncTheme.text200)
                    }

                    detailSection(title: "Project Name:", value: project.name)
                    detailSection(title: "Description:", value: project.description)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Tech Stack:")
                            .font(SkillSyncTheme.font(14, weight: .semibold))
                            .foregroundStyle(SkillSyncTheme.text100)
                        if project.techStack.isEmpty {
                            Text("N/A")
                                .font(SkillSyncTheme.font(14))
                                .foregroundStyle(SkillSyncTheme.text200)
                        } else {
                            FlowLayout(spacing: 8) {
                                ForEach(project.techStack, id: \.self) { tech in
                                    SkillChipView(title: tech)
                                }
                            }
                        }
                    }

                    HStack(spacing: 24) {
                        detailSection(title: "Start Date:", value: (project.startDate?.isEmpty == false ? project.startDate! : "N/A"))
                        detailSection(title: "End Date:", value: (project.endDate?.isEmpty == false ? project.endDate! : "N/A"))
                    }

                    // Inline status edit matching Project.jsx
                    HStack(spacing: 12) {
                        Text("Status:")
                            .font(SkillSyncTheme.font(14, weight: .semibold))
                            .foregroundStyle(SkillSyncTheme.text100)

                        if !isEditingStatus {
                            Text(editedStatus.rawValue)
                                .font(SkillSyncTheme.font(14))
                                .foregroundStyle(SkillSyncTheme.accent200)

                            Button {
                                isEditingStatus = true
                            } label: {
                                Text("Edit")
                                    .font(SkillSyncTheme.font(13, weight: .medium))
                                    .foregroundStyle(SkillSyncTheme.primary300)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 5)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .stroke(SkillSyncTheme.primary200, lineWidth: 1)
                                    )
                            }
                            .buttonStyle(.plain)
                        } else {
                            Picker("Status", selection: $editedStatus) {
                                ForEach(AppConstants.projectStatuses) { item in
                                    Text(item.rawValue).tag(item)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(SkillSyncTheme.accent200)
                            .background(SkillSyncTheme.bg300)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                            Button {
                                Task {
                                    try? await appState.updateProjectStatus(projectId: project.id, status: editedStatus)
                                    isEditingStatus = false
                                    withAnimation { selectedProject = nil }
                                }
                            } label: {
                                Text("Save")
                                    .font(SkillSyncTheme.font(13, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(SkillSyncTheme.primaryGradient)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // Team Members
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Team Members:")
                            .font(SkillSyncTheme.font(14, weight: .semibold))
                            .foregroundStyle(SkillSyncTheme.text100)

                        if project.teamMembers.isEmpty {
                            Text("No team members assigned")
                                .font(SkillSyncTheme.font(14))
                                .foregroundStyle(SkillSyncTheme.text200)
                        } else {
                            FlowLayout(spacing: 16) {
                                ForEach(project.teamMembers) { member in
                                    Button {
                                        withAnimation { selectedProject = nil }
                                        appState.openOwnProfile()
                                    } label: {
                                        HStack(spacing: 8) {
                                            ZStack {
                                                Circle()
                                                    .fill(SkillSyncTheme.avatarBlue)
                                                    .frame(width: 34, height: 34)
                                                Text(String(member.name.prefix(1)).uppercased())
                                                    .font(SkillSyncTheme.font(14, weight: .bold))
                                                    .foregroundStyle(.white)
                                            }
                                            Text(member.name)
                                                .font(SkillSyncTheme.font(14))
                                                .foregroundStyle(SkillSyncTheme.text100)
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }

                    HStack {
                        Spacer()
                        Button {
                            withAnimation { selectedProject = nil }
                        } label: {
                            Text("Close")
                                .font(SkillSyncTheme.font(14, weight: .semibold))
                                .foregroundStyle(.white)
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
            .frame(maxHeight: 540)
        }
    }

    private func detailSection(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(SkillSyncTheme.font(14, weight: .semibold))
                .foregroundStyle(SkillSyncTheme.text100)
            Text(value)
                .font(SkillSyncTheme.font(14))
                .foregroundStyle(SkillSyncTheme.text200)
        }
    }
}
