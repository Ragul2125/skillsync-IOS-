import SwiftUI

struct CreateProjectModal: View {
    @EnvironmentObject var appState: AppState
    let onClose: () -> Void

    @State private var name: String = ""
    @State private var description: String = ""
    @State private var techInput: String = ""
    @State private var techStack: [String] = []
    @State private var status: ProjectStatus = .planned
    @State private var startDate: Date = Date()
    @State private var endDate: Date = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date()
    @State private var isLoading: Bool = false
    @State private var errorMessage: String = ""

    var body: some View {
        ModalOverlayView(onDismiss: onClose) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("New Project")
                            .font(SkillSyncTheme.font(24, weight: .semibold))
                            .foregroundStyle(SkillSyncTheme.primary300)
                        Text("Create and track your project progress")
                            .font(SkillSyncTheme.font(14))
                            .foregroundStyle(SkillSyncTheme.text200)
                    }

                    TextField(
                        "",
                        text: $name,
                        prompt: Text("Project Name").foregroundStyle(SkillSyncTheme.text200.opacity(0.55))
                    )
                    .skillSyncInput()

                    TextField(
                        "",
                        text: $description,
                        prompt: Text("Project Description").foregroundStyle(SkillSyncTheme.text200.opacity(0.55)),
                        axis: .vertical
                    )
                    .lineLimit(3...5)
                    .skillSyncInput()

                    if !techStack.isEmpty {
                        FlowLayout(spacing: 8) {
                            ForEach(techStack, id: \.self) { tech in
                                SkillChipView(title: tech, removable: true) {
                                    techStack.removeAll { $0 == tech }
                                }
                            }
                        }
                    }

                    HStack(spacing: 10) {
                        TextField(
                            "",
                            text: $techInput,
                            prompt: Text("Add Tech Stack (Press Enter)").foregroundStyle(SkillSyncTheme.text200.opacity(0.55))
                        )
                        .skillSyncInput()
                        .submitLabel(.done)
                        .onSubmit { addTech() }

                        Button {
                            addTech()
                        } label: {
                            Text("Add")
                                .font(SkillSyncTheme.font(14, weight: .medium))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(SkillSyncTheme.primary200)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }

                    HStack {
                        Text("Status")
                            .font(SkillSyncTheme.font(14, weight: .medium))
                            .foregroundStyle(SkillSyncTheme.text200)
                        Spacer()
                        Picker("Status", selection: $status) {
                            ForEach(AppConstants.projectStatuses) { item in
                                Text(item.rawValue).tag(item)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(SkillSyncTheme.accent200)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(SkillSyncTheme.bg300)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }

                    VStack(spacing: 10) {
                        DatePicker(
                            "Start Date",
                            selection: $startDate,
                            displayedComponents: .date
                        )
                        .font(SkillSyncTheme.font(14))
                        .foregroundStyle(SkillSyncTheme.text200)
                        .tint(SkillSyncTheme.accent200)

                        DatePicker(
                            "End Date",
                            selection: $endDate,
                            displayedComponents: .date
                        )
                        .font(SkillSyncTheme.font(14))
                        .foregroundStyle(SkillSyncTheme.text200)
                        .tint(SkillSyncTheme.accent200)
                    }

                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .font(SkillSyncTheme.font(13))
                            .foregroundStyle(SkillSyncTheme.errorRed)
                    }

                    HStack {
                        Button {
                            onClose()
                        } label: {
                            Text("Cancel")
                                .font(SkillSyncTheme.font(14, weight: .medium))
                                .foregroundStyle(SkillSyncTheme.primary300)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .stroke(SkillSyncTheme.primary200, lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                        .disabled(isLoading)

                        Spacer()

                        Button {
                            Task { await create() }
                        } label: {
                            Text(isLoading ? "Creating..." : "Create Project")
                                .font(SkillSyncTheme.font(14, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(SkillSyncTheme.primaryGradient)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .disabled(isLoading)
                    }
                    .padding(.top, 8)
                }
            }
            .frame(maxHeight: 540)
        }
    }

    private func addTech() {
        let trimmed = techInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !techStack.contains(trimmed) else { return }
        techStack.append(trimmed)
        techInput = ""
    }

    private func create() async {
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty,
              !description.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Name and Description are required"
            return
        }
        errorMessage = ""
        isLoading = true
        defer { isLoading = false }
        do {
            try await appState.createProject(
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                description: description.trimmingCharacters(in: .whitespacesAndNewlines),
                techStack: techStack,
                status: status,
                startDate: DateHelpers.formatDate(startDate),
                endDate: DateHelpers.formatDate(endDate)
            )
            onClose()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
