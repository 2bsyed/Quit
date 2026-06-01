import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../models/user_profile.dart';
import '../models/achievement.dart';
import '../services/storage_service.dart';
import '../services/gamification_service.dart';
import '../data/achievements_data.dart';
import '../models/reminder.dart';
import '../services/notification_service.dart';

class HabitProvider extends ChangeNotifier {
  final StorageService _storage;

  List<Habit> _habits = [];
  UserProfile _profile = UserProfile();
  List<UnlockedAchievement> _unlockedAchievements = [];
  List<String> _newlyUnlockedIds = [];
  List<Reminder> _reminders = [];
  bool _isLoaded = false;

  HabitProvider(this._storage);

  List<Habit> get habits => _habits;
  UserProfile get profile => _profile;
  List<UnlockedAchievement> get unlockedAchievements => _unlockedAchievements;
  List<String> get newlyUnlockedIds => _newlyUnlockedIds;
  List<Reminder> get reminders => _reminders;
  bool get isLoaded => _isLoaded;
  bool get isOnboarded => _storage.isOnboarded;

  Set<String> get unlockedIds =>
      _unlockedAchievements.map((a) => a.achievementId).toSet();

  Future<void> loadAll() async {
    _habits = await _storage.getHabits();
    _profile = await _storage.getProfile();
    _unlockedAchievements = await _storage.getUnlockedAchievements();
    _reminders = await _storage.getReminders();
    _isLoaded = true;
    _refreshProfile();
    notifyListeners();
  }

  Future<void> addHabit(HabitType type, DateTime quitDate) async {
    final habit = Habit(
      id: '${type.name}_${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      quitDate: quitDate,
    );
    _habits.add(habit);
    await _storage.saveHabits(_habits);
    _refreshProfile();
    _checkAchievements();
    notifyListeners();
  }

  Future<void> relapse(String habitId) async {
    final index = _habits.indexWhere((h) => h.id == habitId);
    if (index == -1) return;

    final habit = _habits[index];
    final currentStreakMin = habit.currentStreakMinutes;
    final longestStreak = currentStreakMin > habit.longestStreakMinutes
        ? currentStreakMin
        : habit.longestStreakMinutes;

    _habits[index] = habit.copyWith(
      quitDate: DateTime.now(),
      relapseCount: habit.relapseCount + 1,
      longestStreakMinutes: longestStreak,
    );

    await _storage.saveHabits(_habits);
    _refreshProfile();
    _checkAchievements();
    notifyListeners();
  }

  Future<void> removeHabit(String habitId) async {
    _habits.removeWhere((h) => h.id == habitId);
    await _storage.saveHabits(_habits);
    _refreshProfile();
    notifyListeners();
  }

  Future<void> setOnboarded() async {
    await _storage.setOnboarded(true);
    notifyListeners();
  }

  void _refreshProfile() {
    _profile = GamificationService.updateProfile(_profile, _habits);
    _profile = _profile.copyWith(
      achievementsEarned: _unlockedAchievements.length,
    );
    _storage.saveProfile(_profile);
  }

  Future<void> _checkAchievements() async {
    final stats = GamificationService.buildStatsMap(_habits, _profile);
    final currentlyUnlocked = unlockedIds.toList();
    final newIds = GamificationService.checkNewAchievements(stats, currentlyUnlocked);

    if (newIds.isNotEmpty) {
      _newlyUnlockedIds = newIds;
      for (final id in newIds) {
        await _storage.unlockAchievement(id);
      }
      _unlockedAchievements = await _storage.getUnlockedAchievements();
      _refreshProfile();
      notifyListeners();
    }
  }

  void clearNewAchievements() {
    _newlyUnlockedIds = [];
    notifyListeners();
  }

  void refresh() {
    _refreshProfile();
    _checkAchievements();
    notifyListeners();
  }

  Future<void> addReminder(TimeOfDay time, String title, String body) async {
    final id = DateTime.now().millisecondsSinceEpoch.remainder(100000);
    final reminder = Reminder(id: id, time: time, title: title, body: body);
    _reminders.add(reminder);
    await _storage.saveReminders(_reminders);
    await NotificationService().scheduleDailyReminder(id, title, body, time.hour, time.minute);
    notifyListeners();
  }

  Future<void> removeReminder(int id) async {
    _reminders.removeWhere((r) => r.id == id);
    await _storage.saveReminders(_reminders);
    await NotificationService().cancelReminder(id);
    notifyListeners();
  }

  Future<void> resetAll() async {
    await _storage.clearAll();
    _habits = [];
    _profile = UserProfile();
    _unlockedAchievements = [];
    _newlyUnlockedIds = [];
    _reminders = [];
    await NotificationService().cancelAll();
    notifyListeners();
  }

  // Helper getters
  int get totalStreakDays => _habits.fold(0, (sum, h) => sum + h.currentStreakDays);

  Achievement? getAchievementById(String id) {
    try {
      return AchievementsData.all.firstWhere((a) => a.id == id);
    } catch (_) {
      return null;
    }
  }
}
