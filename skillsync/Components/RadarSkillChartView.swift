import SwiftUI

/// Native SwiftUI Canvas Radar Chart replicating RadarSkillChart.jsx
struct RadarSkillChartView: View {
    let skills: [String]
    let skillLevels: [String: Int]

    @State private var selectedIndex: Int? = nil

    private var labels: [String] {
        let base = skills.isEmpty
            ? ["React", "Node.js", "UI Design", "MongoDB", "Python", "Communication"]
            : skills
        return Array(base.prefix(8))
    }

    private var values: [Double] {
        labels.enumerated().map { idx, label in
            if let explicit = skillLevels[label] {
                return Double(min(max(explicit, 0), 100)) / 100.0
            }
            // Deterministic fallback value (65...95) matching RadarSkillChart.jsx range
            let hash = abs(label.hashValue + idx * 17)
            let score = 65 + (hash % 31)
            return Double(score) / 100.0
        }
    }

    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let radius = max(40, size * 0.33)
            let count = labels.count

            ZStack {
                Canvas { context, _ in
                    guard count >= 3 else { return }

                    // 1. Concentric grid polygons (--primary-300: #ACC2EF)
                    let levels = 5
                    for level in 1...levels {
                        let r = radius * CGFloat(level) / CGFloat(levels)
                        var gridPath = Path()
                        for i in 0..<count {
                            let pt = point(center: center, radius: r, index: i, count: count)
                            if i == 0 { gridPath.move(to: pt) } else { gridPath.addLine(to: pt) }
                        }
                        gridPath.closeSubpath()
                        context.stroke(
                            gridPath,
                            with: .color(SkillSyncTheme.primary300.opacity(0.45)),
                            lineWidth: 1
                        )
                    }

                    // 2. Angle lines (--bg-300: #374357)
                    for i in 0..<count {
                        let pt = point(center: center, radius: radius, index: i, count: count)
                        var line = Path()
                        line.move(to: center)
                        line.addLine(to: pt)
                        context.stroke(line, with: .color(SkillSyncTheme.bg300), lineWidth: 1)
                    }

                    // 3. Data polygon fill (rgba(31,58,95,0.5)) & stroke (#3D5A80)
                    var dataPath = Path()
                    for i in 0..<count {
                        let pt = point(center: center, radius: radius * CGFloat(values[i]), index: i, count: count)
                        if i == 0 { dataPath.move(to: pt) } else { dataPath.addLine(to: pt) }
                    }
                    dataPath.closeSubpath()
                    context.fill(dataPath, with: .color(SkillSyncTheme.primary100.opacity(0.55)))
                    context.stroke(dataPath, with: .color(SkillSyncTheme.accent100), lineWidth: 2)

                    // 4. Data points (--primary-200: #4D648D)
                    for i in 0..<count {
                        let pt = point(center: center, radius: radius * CGFloat(values[i]), index: i, count: count)
                        let ptRadius: CGFloat = (selectedIndex == i) ? 6 : 4
                        let rect = CGRect(x: pt.x - ptRadius, y: pt.y - ptRadius, width: ptRadius * 2, height: ptRadius * 2)
                        context.fill(Path(ellipseIn: rect), with: .color(SkillSyncTheme.primary200))
                        context.stroke(
                            Path(ellipseIn: rect),
                            with: .color(selectedIndex == i ? SkillSyncTheme.accent200 : SkillSyncTheme.accent100),
                            lineWidth: 1.5
                        )
                    }
                }

                // 5. Skill Labels (#FFFFFF)
                ForEach(0..<count, id: \.self) { i in
                    let labelPt = point(center: center, radius: radius + 24, index: i, count: count)
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedIndex = (selectedIndex == i) ? nil : i
                        }
                    } label: {
                        Text(labels[i])
                            .font(SkillSyncTheme.font(12, weight: selectedIndex == i ? .semibold : .regular))
                            .foregroundStyle(selectedIndex == i ? SkillSyncTheme.accent200 : SkillSyncTheme.text100)
                            .lineLimit(1)
                    }
                    .buttonStyle(.plain)
                    .position(labelPt)
                }

                // Interactive tooltip matching Chart.js tooltip styling
                if let idx = selectedIndex, idx < count {
                    let score = Int((values[idx] * 100).rounded())
                    VStack(spacing: 2) {
                        Text(labels[idx])
                            .font(SkillSyncTheme.font(12, weight: .semibold))
                            .foregroundStyle(SkillSyncTheme.accent200)
                        Text("\(score)%")
                            .font(SkillSyncTheme.font(12))
                            .foregroundStyle(SkillSyncTheme.text100)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(SkillSyncTheme.primary100)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(SkillSyncTheme.accent200.opacity(0.4), lineWidth: 1)
                    )
                    .position(x: center.x, y: 18)
                }
            }
        }
        .frame(height: 250)
    }

    private func point(center: CGPoint, radius: CGFloat, index: Int, count: Int) -> CGPoint {
        let angle = (Double(index) * 2.0 * .pi / Double(count)) - (.pi / 2.0)
        return CGPoint(
            x: center.x + CGFloat(cos(angle)) * radius,
            y: center.y + CGFloat(sin(angle)) * radius
        )
    }
}
