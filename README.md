<div align="center">

# 🎮 QuitQuest

### Gamified Habit-Quitting RPG Built with Flutter

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.10-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev/)
[![State](https://img.shields.io/badge/State-Provider_%2B_Hive-orange?style=for-the-badge)](https://pub.dev/packages/provider)
[![License: MIT](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)

<p align="center">
  <b>QuitQuest</b> turns breaking bad habits into an RPG progression journey—combining streak timelines, achievement badges, milestone recovery metrics, progress charts, and local motivational reminders.
</p>

</div>

---

## ✨ Features

- **Habit Tracking & Recovery Timeline**: Track clean streaks, relapses, and health/savings milestones (`timeline_screen.dart`).
- **RPG Progression & Achievements**: Unlockable badges, levels, and celebratory feedback (`confetti`, `flutter_animate`, `percent_indicator`).
- **Visual Analytics**: Interactive progress charts powered by `fl_chart`.
- **Offline Local Persistence**: Fast local storage using `hive_flutter` and `shared_preferences`.
- **Scheduled Reminders**: Local motivational notifications (`flutter_local_notifications`, `timezone`).

---

## 📁 Project Structure

```text
lib/
├── main.dart         # App entry point
├── data/             # Static achievement, milestone & cigarette recovery datasets
├── models/           # Habit, Achievement, Milestone, Reminder & UserProfile models
├── providers/        # Provider state management
├── screens/          # Splash, Onboarding, Home, Habit Detail, Timeline, Progress, Achievements & Profile
├── services/         # Local storage & notification services
├── theme/            # App color palette & typography
└── widgets/          # Reusable UI components
```

---

## 🚀 Getting Started

```bash
flutter pub get
flutter run
```

---

## 📝 License

Distributed under the MIT License. See [`LICENSE`](LICENSE) for more information.
