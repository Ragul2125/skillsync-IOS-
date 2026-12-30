import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @State private var isEditing: Bool = false

    private var profile: UserProfile {
        appState.viewedProfile ?? appState.currentUser ?? UserProfile(
            id: "guest",
            name: "User",
            email: "",
            title: "Developer",
            experience: "0",
            bio: "Passionate developer building scalable web applications.",
            skills: ["React", "Node", "MongoDB"],
            imageName: "default_avatar",
            overallRating: 4.8,
            completionRate: 95,
            onTimeDeliveryRate: 95,
            communicationRating: 4.7,
            skillLevels: [:],
            projects: []
        )
    }

    private var isOwnProfile: Bool {
        appState.viewedProfile == nil || appState.viewedProfile?.id == appState.currentUser?.id
    }

    var body: some View {
        ZStack {
            SkillSyncTheme.bg100.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    if !isOwnProfile {
                        HStack {
                            Button {
                                appState.openOwnProfile()
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: "chevron.left")
                                    Text("Back to My Profile")
                                }
                                .font(SkillSyncTheme.font(14, weight: .medium))
                                .foregroundStyle(SkillSyncTheme.accent200)
                            }
                            .buttonStyle(.plain)
                            Spacer()
                        }
                    }

                    aboutCard
                    performanceCard
                    projectTimelineCard
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .padding(.bottom, 20)
            }

            if isEditing {
                ProfileSetupView(
                    isEditMode: true,
                    initialProfile: profile,
                    onClose: { withAnimation { isEditing = false } }
                )
            }
        }
    }

    // MARK: - About Card (Profile.jsx)
    private var aboutCard: some View {
        VStack(spacing: 16) {
            AvatarView(
                name: profile.name,
                imageName: profile.imageName ?? "default_avatar",
                size: 112
            )

            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center) {
                    Text(profile.name)
                        .font(SkillSyncTheme.font(24, weight: .semibold))
                        .foregroundStyle(SkillSyncTheme.text100)
                    Spacer()
                    if isOwnProfile {
                        Button {
                            withAnimation { isEditing = true }
                        } label: {
                            Text("Edit Profile")
                                .font(SkillSyncTheme.font(14, weight: .medium))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(SkillSyncTheme.primary100)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }

                Text(profile.title)
                    .font(SkillSyncTheme.font(17))
                    .foregroundStyle(SkillSyncTheme.accent200)

                Text(profile.bio)
                    .font(SkillSyncTheme.font(15))
                    .foregroundStyle(SkillSyncTheme.primary300)
                    .lineSpacing(4)

                FlowLayout(spacing: 8) {
                    ForEach(profile.skills, id: \.self) { skill in
                        SkillChipView(title: skill)
                    }
                }

                if isOwnProfile {
                    Button {
                        appState.logout()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Logout")
                        }
                        .font(SkillSyncTheme.font(14, weight: .medium))
                        .foregroundStyle(SkillSyncTheme.primary300)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(SkillSyncTheme.bg100)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(SkillSyncTheme.primary100, lineWidth: 1.5)
                        )
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 4)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(20)
        .skillSyncCard(background: SkillSyncTheme.bg200, borderColor: SkillSyncTheme.primary100, borderWidth: 2, cornerRadius: 20)
    }

    // MARK: - Performance & Skill Distribution (Profile.jsx + RadarSkillChart.jsx)
    private var performanceCard: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Performance Metrics")
                    .font(SkillSyncTheme.font(20, weight: .semibold))
                    .foregroundStyle(SkillSyncTheme.text100)

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Overall Rating")
                            .font(SkillSyncTheme.font(15))
                            .foregroundStyle(SkillSyncTheme.text200)
                        Spacer()
                        Text(String(format: "%.1f/5.0", profile.overallRating))
                            .font(SkillSyncTheme.font(15, weight: .semibold))
                            .foregroundStyle(SkillSyncTheme.text100)
                    }
                    RatingStarsView(rating: profile.overallRating)
                }

                metricProgressBar(title: "Project Completion Rate", value: profile.completionRate)
                metricProgressBar(title: "On-time Delivery", value: profile.onTimeDeliveryRate)

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Communication")
                            .font(SkillSyncTheme.font(15))
                            .foregroundStyle(SkillSyncTheme.text200)
                        Spacer()
                        Text(String(format: "%.1f/5.0", profile.communicationRating))
                            .font(SkillSyncTheme.font(15, weight: .semibold))
                            .foregroundStyle(SkillSyncTheme.text100)
                    }
                    RatingStarsView(rating: profile.communicationRating)
                }
            }

            Divider().overlay(SkillSyncTheme.primary100)

            VStack(alignment: .leading, spacing: 10) {
                Text("Skill Distribution")
                    .font(SkillSyncTheme.font(20, weight: .semibold))
                    .foregroundStyle(SkillSyncTheme.text100)

                RadarSkillChartView(
                    skills: profile.skills,
                    skillLevels: profile.skillLevels
                )
            }
        }
        .padding(20)
        .skillSyncCard(background: SkillSyncTheme.bg200, borderColor: SkillSyncTheme.primary100, borderWidth: 2, cornerRadius: 20)
    }

    private func metricProgressBar(title: String, value: Int) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(SkillSyncTheme.font(15))
                    .foregroundStyle(SkillSyncTheme.text200)
                Spacer()
                Text("\(value)%")
                    .font(SkillSyncTheme.font(15, weight: .semibold))
                    .foregroundStyle(SkillSyncTheme.text100)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white)
                        .frame(height: 7)
                    Capsule()
                        .fill(SkillSyncTheme.accent100)
                        .frame(width: geo.size.width * CGFloat(min(max(value, 0), 100)) / 100.0, height: 7)
                }
            }
            .frame(height: 7)
        }
    }

    // MARK: - Project Timeline (ProjectTimeline.jsx)
    private var projectTimelineCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Project History")
                .font(SkillSyncTheme.font(20, weight: .semibold))
                .foregroundStyle(SkillSyncTheme.text100)

            if profile.projects.isEmpty {
                Text("No project history available yet.")
                    .font(SkillSyncTheme.font(14))
                    .foregroundStyle(SkillSyncTheme.text200)
            } else {
                VStack(spacing: 18) {
                    ForEach(Array(profile.projects.enumerated()), id: \.element.id) { idx, project in
                        HStack(alignment: .top, spacing: 12) {
                            // Timeline Dot & Line
                            VStack(spacing: 0) {
                                Circle()
                                    .fill(SkillSyncTheme.accent200)
                                    .frame(width: 15, height: 15)
                                    .padding(.top, 4)
                                if idx < profile.projects.count - 1 {
                                    Rectangle()
                                        .fill(SkillSyncTheme.accent200)
                                        .frame(width: 1.5)
                                        .frame(maxHeight: .infinity)
                                }
                            }
                            .frame(width: 18)

                            // Timeline Card
                            VStack(alignment: .leading, spacing: 10) {
                                HStack(alignment: .center) {
                                    Text(project.name)
                                        .font(SkillSyncTheme.font(17, weight: .semibold))
                                        .foregroundStyle(SkillSyncTheme.text100)
                                    Spacer()
                                    Image(project.status == .completed ? "icon_project_completed" : "icon_project_in_progress")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 24, height: 24)
                                }

                                if let start = project.startDate, !start.isEmpty {
                                    Text("\(start) - \(project.endDate?.isEmpty == false ? project.endDate! : "Present")")
                                        .font(SkillSyncTheme.font(13))
                                        .foregroundStyle(Color.gray)
                                }

                                Text(project.description)
                                    .font(SkillSyncTheme.font(14))
                                    .foregroundStyle(SkillSyncTheme.accent200)
                                    .lineSpacing(3)

                                FlowLayout(spacing: 8) {
                                    ForEach(project.techStack, id: \.self) { tag in
                                        Text(tag)
                                            .font(SkillSyncTheme.font(12, weight: .medium))
                                            .foregroundStyle(SkillSyncTheme.primary300)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 5)
                                            .background(SkillSyncTheme.primary100)
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    }
                                }
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(SkillSyncTheme.bg100)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .shadow(color: Color.black.opacity(0.15), radius: 3, x: 0, y: 1)
                        }
                    }
                }
            }
        }
        .padding(20)
        .skillSyncCard(background: SkillSyncTheme.bg200, borderColor: SkillSyncTheme.primary100, borderWidth: 2, cornerRadius: 20)
    }
}
