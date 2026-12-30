import Foundation

enum DateHelpers {
    private static let isoFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f
    }()

    /// Matches MyProject.jsx `calculateProgress(startDate, endDate)`
    static func calculateProgress(startDate: String?, endDate: String?, now: Date = Date()) -> Int {
        guard let startStr = startDate, !startStr.isEmpty,
              let endStr = endDate, !endStr.isEmpty,
              let start = parseDate(startStr),
              let end = parseDate(endStr),
              end > start else {
            return 0
        }
        if now < start { return 0 }
        if now > end { return 100 }
        let total = end.timeIntervalSince(start)
        let elapsed = now.timeIntervalSince(start)
        let pct = Int((elapsed / total * 100.0).rounded())
        return min(max(pct, 0), 100)
    }

    static func parseDate(_ string: String) -> Date? {
        if let d = isoFormatter.date(from: string) {
            return d
        }
        let isoFull = ISO8601DateFormatter()
        isoFull.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = isoFull.date(from: string) { return d }
        isoFull.formatOptions = [.withInternetDateTime]
        return isoFull.date(from: string)
    }

    static func formatDate(_ date: Date) -> String {
        isoFormatter.string(from: date)
    }

    /// Matches Notification.jsx `getTimeAgo(dateString)`
    static func timeAgo(from date: Date, relativeTo now: Date = Date()) -> String {
        let seconds = max(0, Int(now.timeIntervalSince(date)))
        if seconds < 60 { return "Just now" }
        if seconds < 3600 { return "\(seconds / 60) minutes ago" }
        if seconds < 86400 { return "\(seconds / 3600) hours ago" }
        return "\(seconds / 86400) days ago"
    }
}
