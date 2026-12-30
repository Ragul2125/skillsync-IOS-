import SwiftUI

// MARK: - Circular Progress Ring (Matches RoundProgress.jsx)
struct RoundProgressView: View {
    let value: Int
    var size: CGFloat = 52
    var lineWidth: CGFloat = 4.5

    private var clampedProgress: Double {
        Double(min(max(value, 0), 100)) / 100.0
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(SkillSyncTheme.progressTrail, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: clampedProgress)
                .stroke(
                    SkillSyncTheme.progressFill,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.45), value: clampedProgress)
            Text("\(value)%")
                .font(SkillSyncTheme.font(size * 0.27, weight: .semibold))
                .foregroundStyle(SkillSyncTheme.text100)
                .minimumScaleFactor(0.6)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Skill Chip
struct SkillChipView: View {
    let title: String
    var gradient: Bool = false
    var removable: Bool = false
    var onRemove: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 6) {
            Text(title)
                .font(SkillSyncTheme.font(13, weight: .medium))
                .foregroundStyle(gradient ? SkillSyncTheme.text100 : SkillSyncTheme.chipText)
                .lineLimit(1)
            if removable {
                Button {
                    onRemove?()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Color(hex: "#FFDDDD"))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background {
            if gradient {
                Capsule().fill(SkillSyncTheme.skillChipGradient)
            } else {
                Capsule().fill(SkillSyncTheme.primary100)
            }
        }
    }
}

// MARK: - Status Badge
struct StatusBadgeView: View {
    let text: String

    var body: some View {
        Text(text)
            .font(SkillSyncTheme.font(12, weight: .medium))
            .foregroundStyle(SkillSyncTheme.primary300)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(SkillSyncTheme.primary100)
            .clipShape(Capsule())
    }
}

// MARK: - Rating Stars (Matches RatingStar.jsx)
struct RatingStarsView: View {
    let rating: Double
    var totalStars: Int = 5
    var size: CGFloat = 20

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<totalStars, id: \.self) { index in
                let filled = Double(index + 1) <= floor(rating)
                let half = Double(index + 1) > floor(rating) && Double(index + 1) - rating <= 0.5
                ZStack {
                    Image(systemName: "star.fill")
                        .font(.system(size: size))
                        .foregroundStyle(Color(hex: "#CCCCCC"))
                    if filled {
                        Image(systemName: "star.fill")
                            .font(.system(size: size))
                            .foregroundStyle(SkillSyncTheme.starGold)
                    } else if half {
                        Image(systemName: "star.leadinghalf.filled")
                            .font(.system(size: size))
                            .foregroundStyle(SkillSyncTheme.starGold)
                    }
                }
            }
        }
    }
}

// MARK: - Underline Top Tab Bar (Matches Matches.scss / Project.css / Chat.css)
struct UnderlineTabBar: View {
    let titles: [String]
    @Binding var selectedIndex: Int
    var onSelect: ((Int) -> Void)? = nil

    var body: some View {
        HStack(spacing: 16) {
            ForEach(Array(titles.enumerated()), id: \.offset) { index, title in
                let isActive = selectedIndex == index
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        selectedIndex = index
                        onSelect?(index)
                    }
                } label: {
                    VStack(spacing: 8) {
                        Text(title)
                            .font(SkillSyncTheme.font(16, weight: isActive ? .medium : .regular))
                            .foregroundStyle(isActive ? SkillSyncTheme.accent200 : SkillSyncTheme.mutedText)
                        Rectangle()
                            .fill(isActive ? SkillSyncTheme.accent200 : Color.clear)
                            .frame(height: 2)
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 10)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .padding(.horizontal, 12)
    }
}

// MARK: - Avatar View
struct AvatarView: View {
    let name: String
    var imageName: String? = "default_avatar"
    var size: CGFloat = 56
    var borderColor: Color? = nil

    var body: some View {
        Group {
            if let imageName = imageName, !imageName.isEmpty, UIImage(named: imageName) != nil {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Circle().fill(SkillSyncTheme.avatarBlue)
                    Text(String(name.prefix(1)).uppercased())
                        .font(SkillSyncTheme.font(size * 0.4, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .overlay {
            if let borderColor = borderColor {
                Circle().stroke(borderColor, lineWidth: 2)
            }
        }
    }
}

// MARK: - Application Status Banner (Matches AiMatchedProject.jsx / MatchedProject.jsx)
struct ApplicationBannerView: View {
    let state: ApplicationBannerState

    private var config: (icon: String, text: String, color: Color) {
        switch state {
        case .processing:
            return ("hourglass", "Processing your application...", SkillSyncTheme.infoBlue)
        case .success(let message):
            return ("checkmark.circle.fill", message, SkillSyncTheme.successGreen)
        case .error(let message):
            return ("xmark.circle.fill", message, SkillSyncTheme.errorRed)
        }
    }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: config.icon)
                .font(.system(size: 16, weight: .semibold))
            Text(config.text)
                .font(SkillSyncTheme.font(14, weight: .medium))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(config.color)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .shadow(color: Color.black.opacity(0.28), radius: 10, x: 0, y: 4)
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
}

// MARK: - Custom Modal Overlay Wrapper
struct ModalOverlayView<Content: View>: View {
    let onDismiss: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        ZStack {
            Color.black.opacity(0.65)
                .ignoresSafeArea()
                .onTapGesture { onDismiss() }

            content()
                .padding(24)
                .frame(maxWidth: 520)
                .background(SkillSyncTheme.bg200)
                .clipShape(RoundedRectangle(cornerRadius: SkillSyncTheme.modalCornerRadius, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: SkillSyncTheme.modalCornerRadius, style: .continuous)
                        .stroke(SkillSyncTheme.primary100, lineWidth: 1.5)
                )
                .shadow(color: Color.black.opacity(0.55), radius: 28, x: 0, y: 12)
                .padding(.horizontal, 18)
                .padding(.vertical, 28)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        }
        .zIndex(999)
    }
}
