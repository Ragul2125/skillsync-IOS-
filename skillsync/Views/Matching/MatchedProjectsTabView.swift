import SwiftUI

struct MatchedProjectsTabView: View {
    @EnvironmentObject var appState: AppState

    @State private var selectedProject: MatchedProject? = nil
    @State private var applyingProject: MatchedProject? = nil
    @State private var formName: String = ""
    @State private var formEmail: String = ""
    @State private var formMessage: String = ""
    @State private var isApplying: Bool = false

    var body: some View {
        ZStack {
            ScrollView(showsIndicators: false) {
                if appState.matchedProjects.isEmpty {
                    Text("No matched projects found. Try to complete your profile")
                        .font(SkillSyncTheme.font(14))
                        .foregroundStyle(SkillSyncTheme.text200)
                        .multilineTextAlignment(.center)
                        .padding(32)
                } else {
                    LazyVStack(spacing: 16) {
                        ForEach(appState.matchedProjects) { match in
                            projectCard(match)
                        }
                    }
                    .padding(16)
                }
            }

            if let match = selectedProject {
                detailModal(match)
            }

            if let match = applyingProject {
                applyFormModal(match)
            }
        }
    }

    private func projectCard(_ match: MatchedProject) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(match.project.name)
                        .font(SkillSyncTheme.font(17, weight: .semibold))
                        .foregroundStyle(SkillSyncTheme.text100)
                    Text("Match: \(match.matchPercentage)%")
                        .font(SkillSyncTheme.font(14))
                        .foregroundStyle(SkillSyncTheme.accent200)
                }
                Spacer()
                RoundProgressView(value: match.matchPercentage, size: 52)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Description")
                    .font(SkillSyncTheme.font(14, weight: .medium))
                    .foregroundStyle(SkillSyncTheme.accent200)
                Text(match.project.description)
                    .font(SkillSyncTheme.font(13))
                    .foregroundStyle(SkillSyncTheme.primary300)
                    .lineLimit(3)
            }

            HStack(spacing: 12) {
                Button {
                    withAnimation { selectedProject = match }
                } label: {
                    Text("View Details")
                        .font(SkillSyncTheme.font(14, weight: .medium))
                        .foregroundStyle(SkillSyncTheme.accent200)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(SkillSyncTheme.bg100)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(SkillSyncTheme.primary100, lineWidth: 2)
                        )
                }
                .buttonStyle(.plain)

                Button {
                    openApplyForm(for: match)
                } label: {
                    Text("Apply")
                        .font(SkillSyncTheme.font(14, weight: .medium))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(SkillSyncTheme.bg300)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .skillSyncCard(background: SkillSyncTheme.bg100, borderColor: SkillSyncTheme.primary100, borderWidth: 2, cornerRadius: 20)
    }

    private func detailModal(_ match: MatchedProject) -> some View {
        ModalOverlayView(onDismiss: { withAnimation { selectedProject = nil } }) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Project Details")
                        .font(SkillSyncTheme.font(22, weight: .semibold))
                        .foregroundStyle(SkillSyncTheme.accent200)
                    Spacer()
                    Button {
                        withAnimation { selectedProject = nil }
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

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Why this match?")
                                .font(SkillSyncTheme.font(15, weight: .semibold))
                                .foregroundStyle(SkillSyncTheme.accent200)
                            Text("💡 \(match.aiReasoning)")
                                .font(SkillSyncTheme.font(14))
                                .italic()
                                .foregroundStyle(SkillSyncTheme.primary300)
                        }
                        .padding(12)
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
                .frame(maxHeight: 340)

                Divider().overlay(SkillSyncTheme.primary100)
                HStack(spacing: 12) {
                    Spacer()
                    Button {
                        withAnimation { selectedProject = nil }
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
                        withAnimation {
                            selectedProject = nil
                            openApplyForm(for: match)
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

    private func applyFormModal(_ match: MatchedProject) -> some View {
        ModalOverlayView(onDismiss: { withAnimation { applyingProject = nil } }) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Apply for \(match.project.name)")
                    .font(SkillSyncTheme.font(20, weight: .semibold))
                    .foregroundStyle(SkillSyncTheme.accent200)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Name")
                        .font(SkillSyncTheme.font(13, weight: .medium))
                        .foregroundStyle(SkillSyncTheme.accent200)
                    TextField("", text: $formName)
                        .skillSyncInput(borderColor: SkillSyncTheme.primary100)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Email")
                        .font(SkillSyncTheme.font(13, weight: .medium))
                        .foregroundStyle(SkillSyncTheme.accent200)
                    TextField("", text: $formEmail)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .skillSyncInput(borderColor: SkillSyncTheme.primary100)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Message")
                        .font(SkillSyncTheme.font(13, weight: .medium))
                        .foregroundStyle(SkillSyncTheme.accent200)
                    TextField(
                        "",
                        text: $formMessage,
                        prompt: Text("Tell us why you're a great fit for this project...")
                            .foregroundStyle(SkillSyncTheme.text200.opacity(0.55)),
                        axis: .vertical
                    )
                    .lineLimit(4...6)
                    .skillSyncInput(borderColor: SkillSyncTheme.primary100)
                }

                HStack(spacing: 12) {
                    Spacer()
                    Button {
                        withAnimation { applyingProject = nil }
                    } label: {
                        Text("Cancel")
                            .font(SkillSyncTheme.font(14, weight: .medium))
                            .foregroundStyle(SkillSyncTheme.mutedText)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(SkillSyncTheme.primary100, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(isApplying)

                    Button {
                        Task {
                            isApplying = true
                            await appState.applyToProject(
                                project: match,
                                name: formName,
                                email: formEmail,
                                message: formMessage
                            )
                            isApplying = false
                            withAnimation { applyingProject = nil }
                        }
                    } label: {
                        Text(isApplying ? "Submitting..." : "Submit Application")
                            .font(SkillSyncTheme.font(14, weight: .medium))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(SkillSyncTheme.bg300)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(isApplying || formName.isEmpty || formEmail.isEmpty || formMessage.isEmpty)
                    .opacity((isApplying || formName.isEmpty || formEmail.isEmpty || formMessage.isEmpty) ? 0.6 : 1)
                }
                .padding(.top, 6)
            }
        }
    }

    private func openApplyForm(for match: MatchedProject) {
        formName = appState.currentUser?.name ?? ""
        formEmail = appState.currentUser?.email ?? ""
        formMessage = ""
        withAnimation { applyingProject = match }
    }
}
