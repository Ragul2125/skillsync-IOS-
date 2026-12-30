import SwiftUI
import CoreText

enum SkillSyncTheme {
    // MARK: - Palette (from Reference_React_App/src/App.css)
    static let primary100 = Color(hex: "#1F3A5F")
    static let primary200 = Color(hex: "#4D648D")
    static let primary300 = Color(hex: "#ACC2EF")
    static let accent100  = Color(hex: "#3D5A80")
    static let accent200  = Color(hex: "#CEE8FF")
    static let text100    = Color(hex: "#FFFFFF")
    static let text200    = Color(hex: "#E0E0E0")
    static let bg100      = Color(hex: "#0F1C2E")
    static let bg200      = Color(hex: "#1F2B3E")
    static let bg300      = Color(hex: "#374357")

    // Additional semantic colors from React modules
    static let mutedText       = Color(hex: "#6B7280")
    static let chipText        = Color(hex: "#BCCFF6")
    static let progressFill    = Color(hex: "#00668C")
    static let progressTrail   = Color(hex: "#EEEEEE")
    static let starGold        = Color(hex: "#F5C518")
    static let infoBlue        = Color(hex: "#3B82F6")
    static let successGreen    = Color(hex: "#10B981")
    static let completedGreen  = Color(hex: "#49CE3F")
    static let warningOrange   = Color(hex: "#DB8942")
    static let errorRed        = Color(hex: "#EF4444")
    static let loginErrorRed   = Color(hex: "#FF4444")
    static let avatarBlue      = Color(hex: "#2563EB")

    // MARK: - Gradients
    static let statCardGradient = LinearGradient(
        stops: [
            .init(color: Color(hex: "#213C61"), location: 0.02),
            .init(color: Color(hex: "#2B456B"), location: 0.30),
            .init(color: Color(hex: "#385178"), location: 0.52),
            .init(color: Color(hex: "#415981"), location: 0.75),
            .init(color: Color(hex: "#4A618A"), location: 0.94),
        ],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let primaryGradient = LinearGradient(
        colors: [primary100, primary200],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let skillChipGradient = LinearGradient(
        colors: [accent100, primary200],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let headingGradient = LinearGradient(
        colors: [text100, accent200],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: - Spacing & Radii
    static let cardCornerRadius: CGFloat = 15
    static let containerCornerRadius: CGFloat = 20
    static let projectCardCornerRadius: CGFloat = 24
    static let buttonCornerRadius: CGFloat = 10
    static let inputCornerRadius: CGFloat = 12
    static let modalCornerRadius: CGFloat = 18

    // MARK: - Typography (Outfit from App.css)
    private static var didRegisterFonts = false

    static func registerFonts() {
        guard !didRegisterFonts else { return }
        didRegisterFonts = true
        let fontNames = [
            "Outfit-Regular",
            "Outfit-Medium",
            "Outfit-SemiBold",
            "Outfit-Bold",
        ]
        for name in fontNames {
            if let url = Bundle.main.url(forResource: name, withExtension: "ttf") ??
                Bundle.main.url(forResource: name, withExtension: "ttf", subdirectory: "Fonts") {
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
        }
    }

    static func font(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let name: String
        switch weight {
        case .bold, .heavy, .black:
            name = "Outfit-Bold"
        case .semibold:
            name = "Outfit-SemiBold"
        case .medium:
            name = "Outfit-Medium"
        default:
            name = "Outfit-Regular"
        }
        return .custom(name, size: size)
    }
}
