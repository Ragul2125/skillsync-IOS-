import Foundation

enum AppConstants {
    static let appName = "SkillSync"

    /// Flip to `true` and set `defaultAPIBaseURL` to your hosted backend URL once deployed.
    static let useLiveBackend = true
    static let defaultAPIBaseURL = "https://skillsync-backend-o0zu.onrender.com/api"
    static let defaultSocketURL = "https://skillsync-backend-o0zu.onrender.com"

    /// Exact role options from Notification.jsx role selection modal
    static let applicationRoles: [String] = [
        "Developer",
        "Frontend Developer",
        "Backend Developer",
        "Full Stack Developer",
        "UI/UX Designer",
        "DevOps Engineer",
        "QA Engineer",
        "Project Manager",
    ]

    /// Exact project status options from CreateProject.jsx and Project.jsx
    static let projectStatuses: [ProjectStatus] = [.planned, .active, .completed]
}
