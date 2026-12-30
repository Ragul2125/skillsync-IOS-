import SwiftUI

struct MainShellView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var isKeyboardVisible: Bool = false

    var body: some View {
        ZStack(alignment: .top) {
            SkillSyncTheme.bg100.ignoresSafeArea()

            if horizontalSizeClass == .regular {
                // iPad / Wide layout matching desktop .sidenav in App.css
                HStack(spacing: 0) {
                    sideBar
                    activeScreen
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            } else {
                // iPhone layout matching mobile .bottom-nav in App.css
                VStack(spacing: 0) {
                    activeScreen
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    if !isKeyboardVisible {
                        bottomNavBar
                    }
                }
            }

            if let banner = appState.applicationBanner {
                ApplicationBannerView(state: banner)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(1001)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            withAnimation(.easeOut(duration: 0.2)) {
                isKeyboardVisible = true
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            withAnimation(.easeOut(duration: 0.2)) {
                isKeyboardVisible = false
            }
        }
    }

    @ViewBuilder
    private var activeScreen: some View {
        switch appState.selectedTab {
        case .dashboard:
            DashboardView()
        case .profile:
            ProfileView()
        case .matches:
            MatchesView()
        case .projects:
            ProjectsView()
        case .chat:
            ChatView()
        }
    }

    // MARK: - Bottom Navigation Bar (App.css <= 900px)
    private var bottomNavBar: some View {
        HStack {
            ForEach(NavigationTab.allCases) { tab in
                let isActive = appState.selectedTab == tab
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        if tab == .profile {
                            appState.viewedProfile = nil
                        }
                        if tab == .chat && appState.selectedTab == .chat {
                            appState.isChatListVisible = true
                        }
                        appState.selectedTab = tab
                    }
                } label: {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: tab.systemIcon)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(isActive ? Color.white : SkillSyncTheme.primary300)
                            .frame(width: 44, height: 40)
                            .background(isActive ? SkillSyncTheme.primary100 : Color.clear)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                        if tab == .chat && appState.unreadNotificationCount > 0 {
                            Circle()
                                .fill(SkillSyncTheme.infoBlue)
                                .frame(width: 8, height: 8)
                                .offset(x: -4, y: 4)
                        }
                    }
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
                .accessibilityLabel(tab.title)
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 8)
        .padding(.horizontal, 8)
        .background(SkillSyncTheme.bg100)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(SkillSyncTheme.bg300)
                .frame(height: 1)
        }
    }

    // MARK: - Sidebar (SideBar.jsx for regular width)
    private var sideBar: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image("skillsync_logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 40, height: 40)
                Text("SkillSync")
                    .font(SkillSyncTheme.font(20, weight: .bold))
                    .foregroundStyle(SkillSyncTheme.text100)
            }
            .padding(.top, 28)
            .padding(.bottom, 40)

            VStack(spacing: 24) {
                ForEach(NavigationTab.allCases) { tab in
                    let isActive = appState.selectedTab == tab
                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            if tab == .profile { appState.viewedProfile = nil }
                            appState.selectedTab = tab
                        }
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: tab.systemIcon)
                                .font(.system(size: 18))
                                .foregroundStyle(isActive ? Color.white : SkillSyncTheme.primary300)
                                .frame(width: 38, height: 38)
                                .background(isActive ? SkillSyncTheme.primary100 : SkillSyncTheme.bg300)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .scaleEffect(isActive ? 1.12 : 1.0)
                            Text(tab.title)
                                .font(SkillSyncTheme.font(17, weight: isActive ? .medium : .regular))
                                .foregroundStyle(SkillSyncTheme.primary300)
                            Spacer()
                        }
                        .padding(.horizontal, 18)
                    }
                    .buttonStyle(.plain)
                }
            }

            Spacer()

            Button {
                appState.logout()
            } label: {
                HStack(spacing: 14) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.system(size: 18))
                        .foregroundStyle(SkillSyncTheme.primary300)
                        .frame(width: 38, height: 38)
                        .background(SkillSyncTheme.bg300)
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    Text("Logout")
                        .font(SkillSyncTheme.font(17))
                        .foregroundStyle(SkillSyncTheme.primary300)
                    Spacer()
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 28)
            }
            .buttonStyle(.plain)
        }
        .frame(width: 210)
        .background(SkillSyncTheme.bg100)
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(SkillSyncTheme.bg300)
                .frame(width: 1)
        }
    }
}
