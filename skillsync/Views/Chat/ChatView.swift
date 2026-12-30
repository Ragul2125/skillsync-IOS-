import SwiftUI

struct ChatView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        ZStack {
            SkillSyncTheme.bg100.ignoresSafeArea()

            VStack(spacing: 0) {
                if appState.isChatListVisible {
                    UnderlineTabBar(
                        titles: ChatSubTab.allCases.map(\.title),
                        selectedIndex: Binding(
                            get: { appState.chatSubTab.rawValue },
                            set: { newValue in
                                appState.chatSubTab = ChatSubTab(rawValue: newValue) ?? .teamChat
                                appState.isChatListVisible = true
                            }
                        )
                    )
                    Divider()
                        .overlay(SkillSyncTheme.primary100)
                }

                switch appState.chatSubTab {
                case .teamChat:
                    TeamChatView()
                case .notifications:
                    NotificationsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(SkillSyncTheme.bg200)
            .clipShape(RoundedRectangle(cornerRadius: SkillSyncTheme.containerCornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: SkillSyncTheme.containerCornerRadius, style: .continuous)
                    .stroke(SkillSyncTheme.primary100, lineWidth: 2)
            )
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
    }
}
