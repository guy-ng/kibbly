# 🏠 Kibbly — Chores Made Fun!

A Flutter mobile app that turns household chores into a family game. Parents set up tasks, kids pick them up, earn points, level up, and redeem rewards.

## ✨ Features (MVP)

- **Family Management** — Create a family, invite members via code, assign roles (Admin / Member / Junior)
- **Task System** — Create, assign, claim, and complete tasks with difficulty levels and scheduling
- **Points & XP** — Earn points for completing tasks, accumulate XP to level up
- **Leaderboard** — Weekly family rankings to keep it competitive
- **Achievements** — Unlock badges for milestones (streaks, speed, variety)
- **Reward Store** — Parents define rewards, kids redeem with earned points
- **Photo Proof** — Optional photo verification for task completion
- **Push Notifications** — Morning reminders, completion alerts, streak warnings

## 🛠 Tech Stack

| Layer | Technology |
|-------|-----------|
| **Framework** | Flutter 3.16+ |
| **State Management** | Riverpod |
| **Routing** | GoRouter |
| **Backend** | Firebase (Auth, Firestore, Storage, Cloud Messaging) |
| **Auth** | Email, Google Sign-In, Apple Sign-In |
| **Platforms** | iOS 15+ / Android 10+ |

## 📁 Project Structure

```
lib/
├── main.dart              # App entry point
├── models/                # Data models (Family, Member, Task, Achievement, Reward)
├── screens/               # All app screens
├── services/              # Auth, Firestore, Notifications
├── providers/             # Riverpod providers
├── widgets/               # Reusable UI components
├── utils/                 # Theme, constants, helpers
└── routes/                # GoRouter configuration
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.16+
- Dart 3.2+
- Firebase project configured
- Xcode (for iOS)
- Android Studio (for Android)

### Setup

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```

2. **Configure Firebase:**
   - Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
   - Add iOS and Android apps
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Run `flutterfire configure` or place config files manually

3. **Run the app:**
   ```bash
   flutter run
   ```

## 🎮 Game Mechanics

### Points System
| Difficulty | Points |
|-----------|--------|
| Easy ⭐ | 10 pts |
| Medium ⭐⭐ | 25 pts |
| Hard ⭐⭐⭐ | 50 pts |
| Epic ⭐⭐⭐⭐ | 100 pts |

### Level Progression
| Level | XP | Title |
|-------|-----|-------|
| 1 | 0 | Rookie Helper |
| 2 | 100 | Task Apprentice |
| 3 | 300 | Chore Champion |
| 4 | 600 | House Hero |
| 5 | 1,000 | Domestic Legend |
| 6 | 1,500 | Master of the House |
| 7 | 2,500 | Supreme Overlord |
| 8 | 4,000 | Household Deity |

### XP vs Wallet
- **XP** always grows — determines your level
- **Wallet points** are spendable in the Reward Store — earned alongside XP but spent separately

## 📋 Screens

1. Splash / Onboarding
2. Sign In / Sign Up
3. Create / Join Family
4. Home Dashboard (Today's tasks, progress, streaks)
5. Task Board (filter by time slot, category, status)
6. Task Detail (claim, complete, photo proof)
7. Create/Edit Task
8. Leaderboard (weekly + all-time)
9. Profile (avatar, level, badges, stats)
10. Reward Store
11. Family Settings
12. Notifications
13. Weekly Report

## 📄 License

Private — All rights reserved.
