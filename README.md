# SkillSync iOS

**Native SwiftUI iOS client for the SkillSync AI-Powered Developer Collaboration Platform.**

SkillSync connects developers with projects using AI-driven matching, real-time team chat, project tracking, and interactive skill analytics.

---

## Features

- **Authentication & Onboarding**
  - Sign In / Create Account with inline validation and animated dark-blue gradient UI
  - Profile setup & editing (title, years of experience, bio, and wrapping skill tags)
- **Dashboard**
  - Live statistics cards (Active Projects, Team Members, Completed Projects, New Matches)
  - Horizontal **My Projects** progress cards, **AI-Matched Developers**, **AI-Matched Projects**, and **My Developers** table
  - Quick actions: **+ New Project** modal and **Find Developers**
- **AI Matching (`Talent` & `Insights`)**
  - Match percentage progress rings (`RoundProgressView`)
  - Developer & Project detail modals with AI match reasoning
  - One-tap **Connect** (starts/opens chat) and **Apply** with status banners
- **Project Management (`Ongoing` / `Completed` / `New`)**
  - Tabbed project list with date-based progress tracking
  - Project Details modal with inline status editing (`planned`, `active`, `completed`) and team member list
- **Developer Profile**
  - Performance Metrics (star ratings and completion/on-time delivery bars)
  - Native SwiftUI `Canvas` **Radar Skill Chart** with tap-to-inspect tooltips
  - Vertical **Project History** timeline
- **Chat & Notifications**
  - Adaptive list/detail **Team Chat** on iPhone and split view on iPad, with keyboard-aware message composer
  - **Notifications** filtered by `Applications`, `New Matches`, and `All Notifications`, plus role-selection acceptance modal

---

## Tech Stack

- **Swift & SwiftUI** (iOS 18.5+)
- **Architecture**: MVVM with `@MainActor` `AppState` (`ObservableObject`)
- **Networking**: `URLSession` (`APISkillSyncService`) with JWT Bearer token persistence
- **Typography**: Bundled `Outfit` font family (`Regular`, `Medium`, `SemiBold`, `Bold`)
- **Charts**: Native SwiftUI `Canvas` (`RadarSkillChartView`) & custom circular progress rings

---

## Project Structure

```
skillsync/
├── skillsync.xcodeproj/
├── skillsync/
│   ├── skillsyncApp.swift
│   ├── ContentView.swift
│   ├── Navigation/           # RootView, MainShellView, NavigationTab
│   ├── Core/
│   │   ├── Theme/            # SkillSyncTheme
│   │   ├── Constants/        # AppConstants (backend URL config)
│   │   ├── Extensions/       # Color+Hex, View+Modifiers
│   │   └── Utilities/        # DateHelpers
│   ├── Models/               # Codable domain models
│   ├── Services/             # SkillSyncServiceProtocol, APISkillSyncService
│   ├── ViewModels/           # AppState
│   ├── Components/           # Reusable UI & RadarSkillChartView
│   ├── Views/                # Authentication, Dashboard, Profile, Matching, Projects, Chat, Notifications
│   └── Resources/            # Outfit fonts & Assets.xcassets
├── PROJECT_STRUCTURE.md
└── README.md
```

---

## Getting Started

1. **Clone the repository**
   ```bash
   git clone https://github.com/Ragul2125/skillsync-IOS-.git
   cd skillsync-IOS-
   ```
2. **Open in Xcode**
   ```bash
   open skillsync.xcodeproj
   ```
3. **Backend Configuration**
   - Configured in `skillsync/Core/Constants/AppConstants.swift`:
     ```swift
     static let defaultAPIBaseURL = "https://skillsync-backend-o0zu.onrender.com/api"
     ```
4. **Build & Run**
   - Select an iOS Simulator (e.g., **iPhone 16**) and press `⌘R`.
