import SwiftUI

struct MatchedDevelopersTabView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedDev: MatchedDeveloper? = nil

    var body: some View {
        ZStack {
            ScrollView(showsIndicators: false) {
                if appState.matchedDevelopers.isEmpty {
                    Text("No matches found. Try updating your profile skills.")
                        .font(SkillSyncTheme.font(14))
                        .foregroundStyle(SkillSyncTheme.text200)
                        .multilineTextAlignment(.center)
                        .padding(32)
                } else {
                    LazyVStack(spacing: 16) {
                        ForEach(appState.matchedDevelopers) { match in
                            developerCard(match)
                        }
                    }
                    .padding(16)
                }
            }

            if let match = selectedDev {
                developerDetailModal(match)
            }
        }
    }

    private func developerCard(_ match: MatchedDeveloper) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                AvatarView(
                    name: match.developer.name,
                    imageName: match.developer.imageName,
                    size: 62
                )
                VStack(alignment: .leading, spacing: 4) {
                    Text(match.developer.name)
                        .font(SkillSyncTheme.font(17, weight: .semibold))
                        .foregroundStyle(SkillSyncTheme.text100)
                        .lineLimit(1)
                    Text(match.developer.title)
                        .font(SkillSyncTheme.font(14))
                        .foregroundStyle(SkillSyncTheme.accent200)
                        .lineLimit(1)
                }
                Spacer()
                RoundProgressView(value: match.matchPercentage, size: 52)
            }

            if let proj = match.sourceProject {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Matched For Project")
                        .font(SkillSyncTheme.font(14, weight: .semibold))
                        .foregroundStyle(SkillSyncTheme.text100)
                    Text(proj.name)
                        .font(SkillSyncTheme.font(14))
                        .foregroundStyle(SkillSyncTheme.primary300)
                }
            }

            HStack(spacing: 12) {
                Button {
                    withAnimation { selectedDev = match }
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
                    Task { await appState.connectWithDeveloper(match.developer) }
                } label: {
                    Text("Connect")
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

    private func developerDetailModal(_ match: MatchedDeveloper) -> some View {
        ModalOverlayView(onDismiss: { withAnimation { selectedDev = nil } }) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Developer Details")
                        .font(SkillSyncTheme.font(22, weight: .semibold))
                        .foregroundStyle(SkillSyncTheme.accent200)
                    Spacer()
                    Button {
                        withAnimation { selectedDev = nil }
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
                        HStack(spacing: 14) {
                            AvatarView(
                                name: match.developer.name,
                                imageName: match.developer.imageName,
                                size: 74,
                                borderColor: SkillSyncTheme.primary100
                            )
                            VStack(alignment: .leading, spacing: 4) {
                                Text(match.developer.name)
                                    .font(SkillSyncTheme.font(20, weight: .semibold))
                                    .foregroundStyle(SkillSyncTheme.accent200)
                                Text(match.developer.title)
                                    .font(SkillSyncTheme.font(14))
                                    .foregroundStyle(SkillSyncTheme.primary300)
                                Text("Match: \(match.matchPercentage)%")
                                    .font(SkillSyncTheme.font(15, weight: .bold))
                                    .foregroundStyle(SkillSyncTheme.bg300)
                            }
                        }

                        if !match.developer.bio.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Bio")
                                    .font(SkillSyncTheme.font(15, weight: .semibold))
                                    .foregroundStyle(SkillSyncTheme.accent200)
                                Text(match.developer.bio)
                                    .font(SkillSyncTheme.font(14))
                                    .foregroundStyle(SkillSyncTheme.primary300)
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Skills")
                                .font(SkillSyncTheme.font(15, weight: .semibold))
                                .foregroundStyle(SkillSyncTheme.accent200)
                            FlowLayout(spacing: 8) {
                                ForEach(match.developer.skills, id: \.self) { skill in
                                    SkillChipView(title: skill)
                                }
                            }
                        }

                        if let proj = match.sourceProject {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Matched for Project")
                                    .font(SkillSyncTheme.font(15, weight: .semibold))
                                    .foregroundStyle(SkillSyncTheme.accent200)

                                VStack(alignment: .leading, spacing: 8) {
                                    Text(proj.name)
                                        .font(SkillSyncTheme.font(16, weight: .semibold))
                                        .foregroundStyle(SkillSyncTheme.accent200)
                                    Text(proj.description)
                                        .font(SkillSyncTheme.font(13))
                                        .foregroundStyle(SkillSyncTheme.primary300)
                                    StatusBadgeView(text: proj.status.rawValue)
                                    FlowLayout(spacing: 6) {
                                        ForEach(proj.techStack, id: \.self) { tech in
                                            SkillChipView(title: tech)
                                        }
                                    }
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(SkillSyncTheme.bg100)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(SkillSyncTheme.primary100, lineWidth: 1)
                                )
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
                .frame(maxHeight: 380)

                Divider().overlay(SkillSyncTheme.primary100)

                HStack(spacing: 12) {
                    Spacer()
                    Button {
                        withAnimation { selectedDev = nil }
                        appState.openDeveloperProfile(match.developer)
                    } label: {
                        Text("View Full Profile")
                            .font(SkillSyncTheme.font(14, weight: .medium))
                            .foregroundStyle(SkillSyncTheme.accent200)
                            .padding(.horizontal, 16)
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
                        withAnimation { selectedDev = nil }
                        Task { await appState.connectWithDeveloper(match.developer) }
                    } label: {
                        Text("Connect")
                            .font(SkillSyncTheme.font(14, weight: .medium))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 18)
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
