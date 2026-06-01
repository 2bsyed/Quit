import '../models/user_profile.dart';
import '../models/habit.dart';
import '../data/achievements_data.dart';
import '../data/cigarette_data.dart';
import '../data/weed_data.dart';
import '../data/porn_data.dart';
import '../data/trauma_bond_data.dart';
import '../models/milestone.dart';

class GamificationService {
  // XP awarded per day clean for each habit
  static const int dailyXpPerHabit = 15;
  // Bonus XP when a milestone unlocks
  static const int milestoneXpMultiplier = 1;
  // HP lost on relapse
  static const int relapseHpLoss = 30;
  // HP regenerated per day clean
  static const int dailyHpRegen = 5;

  /// Calculate total XP earned from all habits
  static int calculateTotalXp(List<Habit> habits) {
    int totalXp = 0;
    for (final habit in habits) {
      // Daily XP
      totalXp += habit.currentStreakDays * dailyXpPerHabit;

      // Milestone XP
      final milestones = getMilestonesForHabit(habit.type);
      for (final m in milestones) {
        if (m.isUnlocked(habit.currentStreak)) {
          totalXp += m.xpReward;
        }
      }
    }
    return totalXp;
  }

  /// Calculate level from total XP
  static int calculateLevel(int totalXp) {
    int level = 1;
    int xpRemaining = totalXp;
    while (xpRemaining >= xpForLevel(level) && level < 100) {
      xpRemaining -= xpForLevel(level);
      level++;
    }
    return level;
  }

  /// XP needed for a given level
  static int xpForLevel(int level) {
    return level * 100 + 50;
  }

  /// Get XP within current level
  static int xpInCurrentLevel(int totalXp) {
    int level = 1;
    int xpRemaining = totalXp;
    while (xpRemaining >= xpForLevel(level) && level < 100) {
      xpRemaining -= xpForLevel(level);
      level++;
    }
    return xpRemaining;
  }

  /// Calculate HP
  static int calculateHp(List<Habit> habits, int maxHp) {
    int hp = maxHp;
    for (final habit in habits) {
      hp -= habit.relapseCount * relapseHpLoss;
      hp += habit.currentStreakDays * dailyHpRegen;
    }
    return hp.clamp(0, maxHp);
  }

  /// Count total unlocked milestones
  static int countUnlockedMilestones(List<Habit> habits) {
    int count = 0;
    for (final habit in habits) {
      final milestones = getMilestonesForHabit(habit.type);
      for (final m in milestones) {
        if (m.isUnlocked(habit.currentStreak)) {
          count++;
        }
      }
    }
    return count;
  }

  /// Get milestones for a habit type
  static List<Milestone> getMilestonesForHabit(HabitType type) {
    switch (type) {
      case HabitType.cigarettes:
        return CigaretteData.milestones;
      case HabitType.weed:
        return WeedData.milestones;
      case HabitType.porn:
        return PornData.milestones;
      case HabitType.traumaBond:
        return TraumaBondData.milestones;
    }
  }

  /// Get withdrawal phases for a habit type
  static List<WithdrawalPhase> getPhasesForHabit(HabitType type) {
    switch (type) {
      case HabitType.cigarettes:
        return CigaretteData.phases;
      case HabitType.weed:
        return WeedData.phases;
      case HabitType.porn:
        return PornData.phases;
      case HabitType.traumaBond:
        return TraumaBondData.phases;
    }
  }

  /// Build stats map for achievement checking
  static Map<String, dynamic> buildStatsMap(List<Habit> habits, UserProfile profile) {
    int maxStreakMinutes = 0;
    int totalRelapses = 0;
    for (final habit in habits) {
      if (habit.currentStreakMinutes > maxStreakMinutes) {
        maxStreakMinutes = habit.currentStreakMinutes;
      }
      totalRelapses += habit.relapseCount;
    }

    return {
      'maxStreakMinutes': maxStreakMinutes,
      'relapseCount': totalRelapses,
      'activeHabits': habits.length,
      'totalMilestones': countUnlockedMilestones(habits),
      'level': profile.level,
      'totalDaysClean': habits.fold(0, (sum, h) => sum + h.currentStreakDays),
    };
  }

  /// Check for newly unlocked achievements
  static List<String> checkNewAchievements(
    Map<String, dynamic> stats,
    List<String> alreadyUnlocked,
  ) {
    final newlyUnlocked = <String>[];
    for (final achievement in AchievementsData.all) {
      if (!alreadyUnlocked.contains(achievement.id) &&
          achievement.checkUnlock(stats)) {
        newlyUnlocked.add(achievement.id);
      }
    }
    return newlyUnlocked;
  }

  /// Update profile based on current state
  static UserProfile updateProfile(UserProfile profile, List<Habit> habits) {
    final totalXp = calculateTotalXp(habits);
    final level = calculateLevel(totalXp);
    final hp = calculateHp(habits, profile.maxHp);
    final totalDays = habits.fold(0, (sum, h) => sum + h.currentStreakDays);

    return profile.copyWith(
      xp: xpInCurrentLevel(totalXp),
      level: level,
      hp: hp,
      totalDaysClean: totalDays,
    );
  }
}
