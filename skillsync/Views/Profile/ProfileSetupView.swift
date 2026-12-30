import SwiftUI

struct ProfileSetupView: View {
    @EnvironmentObject var appState: AppState

    let isEditMode: Bool
    var initialProfile: UserProfile? = nil
    var onClose: () -> Void

    @State private var title: String = ""
    @State private var experience: String = ""
    @State private var bio: String = ""
    @State private var skillInput: String = ""
    @State private var skills: [String] = []
    @State private var isLoading: Bool = false
    @State private var errorMessage: String = ""

    var body: some View {
        Group {
            if isEditMode {
                ModalOverlayView(onDismiss: onClose) {
                    formContent
                }
            } else {
                ZStack {
                    SkillSyncTheme.bg100.ignoresSafeArea()
                    ScrollView {
                        formContent
                            .padding(24)
                            .frame(maxWidth: 520)
                            .background(SkillSyncTheme.bg200)
                            .clipShape(RoundedRectangle(cornerRadius: SkillSyncTheme.modalCornerRadius, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: SkillSyncTheme.modalCornerRadius, style: .continuous)
                                    .stroke(SkillSyncTheme.primary100, lineWidth: 1.5)
                            )
                            .shadow(color: Color.black.opacity(0.45), radius: 24, x: 0, y: 10)
                            .padding(18)
                    }
                }
            }
        }
        .onAppear {
            let source = initialProfile ?? appState.currentUser
            if let source = source {
                title = source.title
                experience = source.experience
                bio = source.bio
                skills = source.skills
            }
        }
    }

    private var formContent: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(isEditMode ? "Edit Profile" : "Complete Your Profile")
                        .font(SkillSyncTheme.font(24, weight: .semibold))
                        .foregroundStyle(SkillSyncTheme.primary300)
                    Text(isEditMode ? "Update your professional details" : "Build your professional identity")
                        .font(SkillSyncTheme.font(14))
                        .foregroundStyle(SkillSyncTheme.text200)
                }
                .padding(.bottom, 6)

                HStack(spacing: 12) {
                    TextField(
                        "",
                        text: $title,
                        prompt: Text("Professional Title").foregroundStyle(SkillSyncTheme.text200.opacity(0.55))
                    )
                    .skillSyncInput()

                    TextField(
                        "",
                        text: $experience,
                        prompt: Text("Years of Experience").foregroundStyle(SkillSyncTheme.text200.opacity(0.55))
                    )
                    .skillSyncInput()
                }

                TextField(
                    "",
                    text: $bio,
                    prompt: Text("Short Bio").foregroundStyle(SkillSyncTheme.text200.opacity(0.55)),
                    axis: .vertical
                )
                .lineLimit(4...6)
                .skillSyncInput()

                HStack(spacing: 10) {
                    TextField(
                        "",
                        text: $skillInput,
                        prompt: Text("Add Skill (React, Node...)").foregroundStyle(SkillSyncTheme.text200.opacity(0.55))
                    )
                    .skillSyncInput()
                    .submitLabel(.done)
                    .onSubmit { addSkill() }

                    Button {
                        addSkill()
                    } label: {
                        Text("Add")
                            .font(SkillSyncTheme.font(14, weight: .medium))
                            .foregroundStyle(SkillSyncTheme.text100)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 12)
                            .background(SkillSyncTheme.primary200)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }

                if !skills.isEmpty {
                    FlowLayout(spacing: 8) {
                        ForEach(skills, id: \.self) { skill in
                            SkillChipView(title: skill, gradient: true, removable: true) {
                                skills.removeAll { $0 == skill }
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }

                if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .font(SkillSyncTheme.font(13))
                        .foregroundStyle(SkillSyncTheme.errorRed)
                        .frame(maxWidth: .infinity, alignment: .center)
                }

                HStack {
                    if isEditMode {
                        Button {
                            onClose()
                        } label: {
                            Text("Cancel")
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
                        .disabled(isLoading)
                    }

                    Spacer()

                    Button {
                        Task { await saveProfile() }
                    } label: {
                        Text(isLoading ? "Saving..." : (isEditMode ? "Update Profile" : "Save Profile"))
                            .font(SkillSyncTheme.font(14, weight: .semibold))
                            .foregroundStyle(SkillSyncTheme.text100)
                            .padding(.horizontal, 22)
                            .padding(.vertical, 12)
                            .background(SkillSyncTheme.primaryGradient)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(isLoading)
                }
                .padding(.top, 10)
            }
        }
        .frame(maxHeight: isEditMode ? 540 : .infinity)
    }

    private func addSkill() {
        let trimmed = skillInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !skills.contains(trimmed) else { return }
        withAnimation { skills.append(trimmed) }
        skillInput = ""
    }

    private func saveProfile() async {
        errorMessage = ""
        isLoading = true
        defer { isLoading = false }
        do {
            try await appState.saveProfile(
                title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                experience: experience.trimmingCharacters(in: .whitespacesAndNewlines),
                bio: bio.trimmingCharacters(in: .whitespacesAndNewlines),
                skills: skills,
                isEditMode: isEditMode
            )
            if isEditMode {
                onClose()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

/// Simple iOS 16+ wrapping chip layout for skill & tech tags
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var rowWidth: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if rowWidth + size.width > maxWidth && rowWidth > 0 {
                totalHeight += rowHeight + spacing
                rowWidth = size.width + spacing
                rowHeight = size.height
            } else {
                rowWidth += size.width + spacing
                rowHeight = max(rowHeight, size.height)
            }
        }
        totalHeight += rowHeight
        return CGSize(width: maxWidth, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX && x > bounds.minX {
                y += rowHeight + spacing
                x = bounds.minX
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
