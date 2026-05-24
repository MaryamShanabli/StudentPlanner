# Student Planner — Academic Mobile App

A cross-platform Flutter mobile application for academic task and schedule management, backed by Firebase Authentication and Cloud Firestore. Built for students to track assignments, manage their weekly class schedule, and run focused study sessions with a built-in Pomodoro timer.

## Features

- **Authentication** — Firebase Auth (email/password) with persistent login state via `StreamBuilder` on `authStateChanges()`
- **Home Dashboard** — Personalized greeting, today's class schedule pulled from Firestore, upcoming tasks sorted by due date
- **Task Management** — Create, edit, delete tasks with title, subject, due date, priority (high/medium/low), completion toggle, and notes
- **Class Schedule** — Weekly timetable view; add/edit classes with name, day, start/end time, location, and color label
- **Study Timer** — Pomodoro-style focus timer with selectable durations (15/25/45/60 min), subject tagging (auto-populated from your classes and tasks), session logging to Firestore
- **Profile Screen** — User profile with dark/light theme toggle (persisted via SharedPreferences)
- **Dark Mode** — Full app-wide theming with custom `AppTheme.lightTheme` / `AppTheme.darkTheme`

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter |
| Language | Dart |
| Authentication | Firebase Auth |
| Database | Cloud Firestore (real-time sync) |
| State Management | `setState` + `StreamBuilder` |
| Local Storage | SharedPreferences (theme preference) |
| Platform | Android / iOS |

## Firestore Data Structure

```
users/{userId}
  displayName, email

classes/{classId}
  userId, title, day (0-6), startTime, endTime, location, colorIndex

tasks/{taskId}
  userId, title, subject, dueDate (Timestamp), priority, completed, notes

sessions/{sessionId}
  userId, subject, duration (minutes), startedAt (Timestamp)
```

## Setup

### Prerequisites
- Flutter SDK (3.x+)
- Android Studio or Xcode
- Firebase project with Auth and Firestore enabled

### Steps

1. Clone the repository
2. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
3. Enable **Email/Password** authentication
4. Enable **Cloud Firestore** (start in test mode for development)
5. Download `google-services.json` and place it in `android/app/`
6. Install dependencies:
   ```bash
   flutter pub get
   ```
7. Run the app:
   ```bash
   flutter run
   ```

> **Note:** The `google-services.json` file is excluded from this repository. You must connect your own Firebase project.

## Project Structure

```
lib/
├── main.dart                   # App entry point, theme setup, auth routing
├── config/
│   ├── theme.dart              # Light and dark ThemeData
│   └── colors.dart             # App color palette
├── models/
│   ├── task_model.dart         # Task + Firestore deserialization
│   ├── class_model.dart        # Class schedule model
│   ├── session_model.dart      # Study session model
│   └── user_model.dart         # User model
├── screens/
│   ├── auth/                   # Login, Signup
│   ├── home/                   # Home dashboard
│   ├── classes/                # Schedule view, Add/Edit class
│   ├── tasks/                  # Task list, Add/Edit task
│   ├── timer/                  # Pomodoro timer
│   └── profile/                # Profile + theme toggle
└── widgets/                    # Reusable components (BottomNav, ClassCard, CustomButton...)
```

## Screenshots

> Add screenshots of the Home screen, Task list, Schedule view, and Timer here.
