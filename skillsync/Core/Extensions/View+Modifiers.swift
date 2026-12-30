import SwiftUI

struct SkillSyncCardModifier: ViewModifier {
    var background: Color = SkillSyncTheme.bg200
    var borderColor: Color = SkillSyncTheme.primary100
    var borderWidth: CGFloat = 2
    var cornerRadius: CGFloat = SkillSyncTheme.cardCornerRadius

    func body(content: Content) -> some View {
        content
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(borderColor, lineWidth: borderWidth)
            )
            .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 3)
    }
}

extension View {
    func skillSyncCard(
        background: Color = SkillSyncTheme.bg200,
        borderColor: Color = SkillSyncTheme.primary100,
        borderWidth: CGFloat = 2,
        cornerRadius: CGFloat = SkillSyncTheme.cardCornerRadius
    ) -> some View {
        modifier(
            SkillSyncCardModifier(
                background: background,
                borderColor: borderColor,
                borderWidth: borderWidth,
                cornerRadius: cornerRadius
            )
        )
    }

    func skillSyncInput(borderColor: Color = SkillSyncTheme.bg300) -> some View {
        self
            .font(SkillSyncTheme.font(14))
            .foregroundStyle(SkillSyncTheme.text100)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(SkillSyncTheme.bg300)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(borderColor, lineWidth: 1)
            )
    }

    func hideKeyboardOnTap() -> some View {
        self.onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}
