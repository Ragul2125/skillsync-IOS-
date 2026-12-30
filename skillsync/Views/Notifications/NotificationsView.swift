import SwiftUI

struct NotificationsView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var selectedFilter: NotificationType = .application
    @State private var selectedApplication: AppNotification? = nil
    @State private var selectedRole: String = "Developer"
    @State private var isAccepting: Bool = false
    @State private var showAcceptedAlert: Bool = false
    @State private var acceptedAlertMessage: String = ""

    private var filteredNotifications: [AppNotification] {
        if selectedFilter == .all {
            return appState.notifications
        }
        return appState.notifications.filter { $0.type == selectedFilter }
    }

    var body: some View {
        ZStack {
            if horizontalSizeClass == .regular {
                HStack(spacing: 0) {
                    categoryList
                        .frame(width: 280)
                        .overlay(alignment: .trailing) {
                            Rectangle().fill(SkillSyncTheme.primary100).frame(width: 2)
                        }
                    notificationList
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            } else {
                if appState.isChatListVisible {
                    categoryList
                } else {
                    notificationList
                }
            }

            if let application = selectedApplication {
                roleSelectionModal(application)
            }
        }
        .alert("Application Accepted", isPresented: $showAcceptedAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(acceptedAlertMessage)
        }
    }

    // MARK: - Category List (Notification.jsx)
    private var categoryList: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                ForEach(NotificationType.allCases) { item in
                    let isActive = selectedFilter == item
                    Button {
                        selectedFilter = item
                        withAnimation { appState.isChatListVisible = false }
                    } label: {
                        HStack(spacing: 12) {
                            Image(item.iconAssetName)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 28, height: 28)
                            Text(item.title)
                                .font(SkillSyncTheme.font(16, weight: .medium))
                                .foregroundStyle(SkillSyncTheme.text100)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(SkillSyncTheme.accent200)
                        }
                        .padding(16)
                        .background(isActive ? SkillSyncTheme.primary100 : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .stroke(SkillSyncTheme.primary100, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
        }
    }

    // MARK: - Filtered Notifications Feed
    private var notificationList: some View {
        VStack(spacing: 0) {
            if horizontalSizeClass != .regular {
                HStack(spacing: 12) {
                    Button {
                        withAnimation { appState.isChatListVisible = true }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(SkillSyncTheme.accent200)
                            .padding(8)
                            .background(SkillSyncTheme.primary100)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)

                    Text(selectedFilter.title)
                        .font(SkillSyncTheme.font(17, weight: .semibold))
                        .foregroundStyle(SkillSyncTheme.accent200)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(SkillSyncTheme.bg100)
                .overlay(alignment: .bottom) {
                    Rectangle().fill(SkillSyncTheme.primary100).frame(height: 2)
                }
            }

            ScrollView(showsIndicators: false) {
                if filteredNotifications.isEmpty {
                    Text("No notifications yet")
                        .font(SkillSyncTheme.font(14))
                        .foregroundStyle(SkillSyncTheme.mutedText)
                        .padding(32)
                } else {
                    LazyVStack(spacing: 0) {
                        ForEach(filteredNotifications) { notif in
                            HStack(alignment: .top, spacing: 12) {
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack(spacing: 8) {
                                        Text(notif.title)
                                            .font(SkillSyncTheme.font(15, weight: .semibold))
                                            .foregroundStyle(SkillSyncTheme.accent200)
                                        if !notif.isRead {
                                            Circle()
                                                .fill(SkillSyncTheme.infoBlue)
                                                .frame(width: 8, height: 8)
                                        }
                                    }
                                    Text(notif.message)
                                        .font(SkillSyncTheme.font(14))
                                        .foregroundStyle(SkillSyncTheme.primary300)
                                        .fixedSize(horizontal: false, vertical: true)
                                    Text(DateHelpers.timeAgo(from: notif.createdAt))
                                        .font(SkillSyncTheme.font(12))
                                        .foregroundStyle(SkillSyncTheme.mutedText)
                                }

                                Spacer()

                                if notif.type == .application && notif.acceptedRole == nil {
                                    Button {
                                        selectedRole = "Developer"
                                        withAnimation { selectedApplication = notif }
                                    } label: {
                                        Text("Connect")
                                            .font(SkillSyncTheme.font(13, weight: .medium))
                                            .foregroundStyle(.white)
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 8)
                                            .background(SkillSyncTheme.bg300)
                                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(16)
                            .background(notif.isRead ? Color.clear : SkillSyncTheme.infoBlue.opacity(0.08))
                            .overlay(alignment: .bottom) {
                                Rectangle().fill(SkillSyncTheme.primary100).frame(height: 1)
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                Task { await appState.markNotificationAsRead(notif) }
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Accept Application Role Modal (Notification.jsx)
    private func roleSelectionModal(_ notif: AppNotification) -> some View {
        ModalOverlayView(onDismiss: { withAnimation { selectedApplication = nil } }) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Accept Application")
                        .font(SkillSyncTheme.font(21, weight: .semibold))
                        .foregroundStyle(SkillSyncTheme.accent200)
                    Spacer()
                    Button {
                        withAnimation { selectedApplication = nil }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(SkillSyncTheme.mutedText)
                    }
                    .buttonStyle(.plain)
                }
                Divider().overlay(SkillSyncTheme.primary100)

                Text("Select the role for this developer:")
                    .font(SkillSyncTheme.font(14))
                    .foregroundStyle(SkillSyncTheme.primary300)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Role")
                        .font(SkillSyncTheme.font(13, weight: .medium))
                        .foregroundStyle(SkillSyncTheme.accent200)

                    Picker("Role", selection: $selectedRole) {
                        ForEach(AppConstants.applicationRoles, id: \.self) { role in
                            Text(role).tag(role)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(SkillSyncTheme.accent200)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(SkillSyncTheme.bg100)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(SkillSyncTheme.primary100, lineWidth: 1)
                    )
                }

                HStack(spacing: 12) {
                    Spacer()
                    Button {
                        withAnimation { selectedApplication = nil }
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
                    .disabled(isAccepting)

                    Button {
                        Task {
                            isAccepting = true
                            do {
                                try await appState.acceptApplication(notification: notif, role: selectedRole)
                                acceptedAlertMessage = "Application accepted! \(selectedRole) has been notified."
                                showAcceptedAlert = true
                                withAnimation { selectedApplication = nil }
                            } catch {
                                // Keep silent or handle inline
                            }
                            isAccepting = false
                        }
                    } label: {
                        Text(isAccepting ? "Accepting..." : "Accept Application")
                            .font(SkillSyncTheme.font(14, weight: .medium))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(SkillSyncTheme.bg300)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(isAccepting)
                }
                .padding(.top, 6)
            }
        }
    }
}
