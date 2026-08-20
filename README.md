# 📝 Tasky — Task Management App

> An offline-first, feature-rich task management app built with Flutter. Powered by **Isar DB** for instant local responsiveness and **Supabase** for secure cloud synchronization and authentication.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev)
[![Isar DB](https://img.shields.io/badge/Database-Isar-blue)](https://isar.dev)
[![Supabase](https://img.shields.io/badge/Backend-Supabase-3FCF8E?logo=supabase)](https://supabase.com)
[![Localization](https://img.shields.io/badge/Languages-EN%20%7C%20AR-orange)](#)

---

## 📸 App Preview

| Home Dashboard | Task Management | Interactive Notifications |
| :---: | :---: | :---: |
| <img src="screenshots/01_dashboard.png" height="480" alt="Dashboard" /> | <img src="screenshots/02_tasks_list.png" height="480" alt="Task List" /> | <img src="screenshots/03_notifications.png" width="240" alt="Notifications" /> |

| Task Details & Attachments | Productivity Analytics | App Settings |
| :---: | :---: | :---: |
| <img src="screenshots/04_task_details.png" height="480" alt="Task Details" /> | <img src="screenshots/05_statistics.png" height="480" alt="Statistics" /> | <img src="screenshots/06_settings.png" height="480" alt="Settings" /> |

### 📱 Home Screen Extensions

| Home Screen Widget | Quick Action App Shortcuts |
| :---: | :---: |
| <img src="screenshots/07_home_widget.png" width="240" alt="Home Screen Widget" /> | <img src="screenshots/08_app_shortcuts.png" width="240" alt="App Shortcuts" /> |

---

## ✨ Comprehensive Features

### 🔐 Authentication & Guest Mode
- **Email/Password Auth:** Full signup/login flow with OTP email verification for signup and password reset.
- **Anonymous / Guest Mode:** Try the app immediately without signing up.
- **Seamless Upgrade:** Guest users can upgrade to an Email/Password account anytime to save progress and unlock cloud features.
- **Guest Reset:** Reset or sign out of guest sessions easily. *(Note: Unsaved guest data expires after 30 days).*

### 🔄 Offline-First Architecture & Sync
- **Isar Local DB:** Instant app performance with zero lag.
- **Supabase Cloud Sync:** Periodic background sync (every 15 min) or immediate manual sync via Settings.
- **Cloud Backup:** Backs up user profile, tasks, subtasks, custom categories, and media attachments once authenticated.

### 📋 Task Management & Lifecycle Rules
- **Flexible Statuses:** Dedicated tabs for **Active**, **Completed**, and **Trash** tasks.
- **Automated Lifecycle & Retention:**
  - ⏳ **Auto-Archive:** Tasks in the **Completed** tab automatically move to **Trash** after **7 days**.
  - 🗑️ **Auto-Purge:** Tasks in the **Trash** tab are **permanently deleted** after **30 days**.
  - ⏱️ **Visual Indicators:** Countdown text indicators display remaining days before auto-archiving/auto-deletion on tasks.
- **Rich Task Details:** Add subtasks, set reminders, assign custom categories, mark priority level, and attach files (images & PDFs). Includes built-in image and PDF editing support.
- **Task Actions:**
  - Mark Complete / Incomplete
  - Set / Remove High Priority
  - Duplicate Task
  - Move to Trash or Delete Permanently
- **Filter & Sorting:** Filter by Category or High Priority. Sort by *Newest Created*, *Oldest Created*, or *Recently Updated*, backed by real-time search.

| Entity / Status | Retention & Auto-Cleanup Policy |
| :--- | :--- |
| **Active Tasks** | Retained indefinitely until completed or moved to trash. |
| **Completed Tasks** | Auto-moves to **Trash** after **7 days** (with visual countdown indicator). |
| **Trashed Tasks** | Auto-deleted **permanently** after **30 days** (with visual countdown indicator). |
| **Guest Profiles** | Expire after **30 days** of inactivity. | Status Notice in Settings |

### 📱 Home Widget & Quick Action Shortcuts
- **Home Screen Widget:** View active tasks and track daily progress directly from your phone's home screen without opening the app.
- **Quick Action App Shortcuts:** Long-press the app icon on your home screen for instant launcher shortcuts:
  - **Add New Task:** Instantly open the full creation view for complex tasks with attachments and subtasks.
  - **Quick Add Task:** Open a lightweight bottom modal sheet to rapidly log a task title and description on the fly.

### 📊 Home Dashboard & Productivity Analytics
- **Home Dashboard:** Greeting header with user avatar, quick Theme Switcher, achieve progress bar, and separated views for High Priority vs. Normal tasks.
- **Analytics View:**
  - **Pie Chart:** Breakdown of Completed, Overdue, and Trashed tasks.
  - **Bar Chart:** Visual distribution of High Priority vs. Low Priority tasks.
  - **Share Stats:** Export and share a clean screenshot of your charts directly from the app.

### 🔔 Interactive Notifications & Reminders
- **Local Reminders:** Timely alerts for scheduled tasks.
- **Actionable Notifications:** Direct **Snooze** or **Mark Complete** actions straight from the lock screen / notification tray.
- **Instant System Feedback:** Native system toast notifications confirm actions (e.g., *"Task Snoozed"* or *"Task Completed"*) immediately without needing to open the app.

### ⚙️ Settings, Customization & Security
- **Multi-Language:** Full native support for **English** and **Arabic** (with RTL layout support).
- **Theme Support:** Segmented light and dark mode toggles.
- **Privacy Mode:** Enable "Hide Content" to blur/hide sensitive task data in the recent apps switcher.
- **Media Optimization:** Built-in toggle for Image Compression before upload.
- **Data Export & Privacy:** Export all task/category data as JSON, clear local data, change password, or delete account.
- **Developer Support:** Dedicated help section featuring direct developer contact and current app versioning.

---

## 🛠️ Tech Stack

- **Framework:** [Flutter](https://flutter.dev) (Dart)
- **Local Database:** [Isar Database](https://isar.dev) (Fast NoSQL Engine)
- **Backend Service:** [Supabase](https://supabase.com) (Auth, Remote Database, Storage & Sync)
- **State Management:** [Flutter BLoC](https://pub.dev/packages/flutter_bloc) — Predictable state management library that helps separate business logic from the UI presentation layer using the BLoC pattern.
- **Notifications:** [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications) (Scheduled Alerts, Interactive Actions & Lock Screen Control)
- **Localization:** [easy_localization](https://pub.dev/packages/easy_localization) (Multi-Language Support, Dynamic EN/AR Switching & RTL Support)

---

## 🚀 Getting Started

### Prerequisites

* [Flutter SDK](https://docs.flutter.dev/get-started/install) (Latest Stable)
* Android Emulator / iOS Simulator
* A Supabase instance with Auth and Database configured

### Installation

1. **Clone the repository:**
   ```bash
   git clone [https://github.com/AbdurrahmanManaa/Tasky.git](https://github.com/AbdurrahmanManaa/Tasky.git)