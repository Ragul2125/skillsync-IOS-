import SwiftUI

struct MatchesView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        ZStack {
            SkillSyncTheme.bg100.ignoresSafeArea()

            VStack(spacing: 0) {
                UnderlineTabBar(
                    titles: MatchesSubTab.allCases.map(\.title),
                    selectedIndex: Binding(
                        get: { appState.matchesSubTab.rawValue },
                        set: { appState.matchesSubTab = MatchesSubTab(rawValue: $0) ?? .talent }
                    )
                )

                Divider()
                    .overlay(SkillSyncTheme.primary100)

                switch appState.matchesSubTab {
                case .talent:
                    MatchedDevelopersTabView()
                case .insights:
                    MatchedProjectsTabView()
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
        }
    }
}
