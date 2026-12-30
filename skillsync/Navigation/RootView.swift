import SwiftUI

struct RootView: View {
    @EnvironmentObject var appState: AppState

    var body: some View {
        Group {
            switch appState.route {
            case .login:
                LoginView()
                    .transition(.opacity)
            case .profileSetup:
                ProfileSetupView(isEditMode: false) {
                    // Handled by AppState
                }
                .transition(.opacity)
            case .main:
                MainShellView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: appState.route)
        .preferredColorScheme(.dark)
    }
}
