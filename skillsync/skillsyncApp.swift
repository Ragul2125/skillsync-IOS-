import SwiftUI

@main
struct skillsyncApp: App {
    @StateObject private var appState = AppState()

    init() {
        SkillSyncTheme.registerFonts()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
        }
    }
}
