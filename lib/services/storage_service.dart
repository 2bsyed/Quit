import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit.dart';
import '../models/user_profile.dart';
import '../models/achievement.dart';
import '../models/reminder.dart';

class StorageService {
  static const String _habitsKey = 'habits';
  static const String _profileKey = 'profile';
  static const String _achievementsKey = 'achievements';
  static const String _onboardedKey = 'onboarded';
  static const String _remindersKey = 'reminders';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // === HABITS ===
  Future<List<Habit>> getHabits() async {
    final String? data = _prefs.getString(_habitsKey);
    if (data == null) return [];
    final List<dynamic> list = jsonDecode(data);
    return list.map((e) => Habit.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveHabits(List<Habit> habits) async {
    final data = jsonEncode(habits.map((h) => h.toMap()).toList());
    await _prefs.setString(_habitsKey, data);
  }

  Future<void> addHabit(Habit habit) async {
    final habits = await getHabits();
    habits.add(habit);
    await saveHabits(habits);
  }

  Future<void> updateHabit(Habit habit) async {
    final habits = await getHabits();
    final index = habits.indexWhere((h) => h.id == habit.id);
    if (index != -1) {
      habits[index] = habit;
      await saveHabits(habits);
    }
  }

  Future<void> removeHabit(String id) async {
    final habits = await getHabits();
    habits.removeWhere((h) => h.id == id);
    await saveHabits(habits);
  }

  // === PROFILE ===
  Future<UserProfile> getProfile() async {
    final String? data = _prefs.getString(_profileKey);
    if (data == null) return UserProfile();
    return UserProfile.fromMap(jsonDecode(data));
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _prefs.setString(_profileKey, jsonEncode(profile.toMap()));
  }

  // === ACHIEVEMENTS ===
  Future<List<UnlockedAchievement>> getUnlockedAchievements() async {
    final String? data = _prefs.getString(_achievementsKey);
    if (data == null) return [];
    final List<dynamic> list = jsonDecode(data);
    return list.map((e) => UnlockedAchievement.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveUnlockedAchievements(List<UnlockedAchievement> achievements) async {
    final data = jsonEncode(achievements.map((a) => a.toMap()).toList());
    await _prefs.setString(_achievementsKey, data);
  }

  Future<void> unlockAchievement(String achievementId) async {
    final achievements = await getUnlockedAchievements();
    if (!achievements.any((a) => a.achievementId == achievementId)) {
      achievements.add(UnlockedAchievement(
        achievementId: achievementId,
        unlockedAt: DateTime.now(),
      ));
      await saveUnlockedAchievements(achievements);
    }
  }

  // === ONBOARDING ===
  bool get isOnboarded => _prefs.getBool(_onboardedKey) ?? false;

  Future<void> setOnboarded(bool value) async {
    await _prefs.setBool(_onboardedKey, value);
  }

  // === REMINDERS ===
  Future<List<Reminder>> getReminders() async {
    final String? data = _prefs.getString(_remindersKey);
    if (data == null) return [];
    return Reminder.deserializeList(data);
  }

  Future<void> saveReminders(List<Reminder> reminders) async {
    await _prefs.setString(_remindersKey, Reminder.serializeList(reminders));
  }

  // === RESET ===
  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
