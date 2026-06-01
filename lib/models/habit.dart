import 'package:flutter/material.dart';

enum HabitType {
  cigarettes,
  weed,
  porn,
  traumaBond,
}

extension HabitTypeExtension on HabitType {
  String get displayName {
    switch (this) {
      case HabitType.cigarettes:
        return 'Quit Smoking';
      case HabitType.weed:
        return 'Quit Weed';
      case HabitType.porn:
        return 'Quit Porn';
      case HabitType.traumaBond:
        return 'Quit Toxic Relationship';
    }
  }

  String get shortName {
    switch (this) {
      case HabitType.cigarettes:
        return 'Cigarettes';
      case HabitType.weed:
        return 'Weed';
      case HabitType.porn:
        return 'Porn';
      case HabitType.traumaBond:
        return 'Trauma Bond';
    }
  }

  String get subtitle {
    switch (this) {
      case HabitType.cigarettes:
        return 'Break free from nicotine';
      case HabitType.weed:
        return 'Clear your mind & lungs';
      case HabitType.porn:
        return 'Rewire your brain';
      case HabitType.traumaBond:
        return 'Heal & reclaim yourself';
    }
  }

  IconData get icon {
    switch (this) {
      case HabitType.cigarettes:
        return Icons.smoke_free;
      case HabitType.weed:
        return Icons.eco;
      case HabitType.porn:
        return Icons.shield;
      case HabitType.traumaBond:
        return Icons.healing;
    }
  }

  String get emoji {
    switch (this) {
      case HabitType.cigarettes:
        return '🚬';
      case HabitType.weed:
        return '🌿';
      case HabitType.porn:
        return '🔒';
      case HabitType.traumaBond:
        return '💔';
    }
  }

  Color get color {
    switch (this) {
      case HabitType.cigarettes:
        return const Color(0xFFFF6B35);
      case HabitType.weed:
        return const Color(0xFF4CAF50);
      case HabitType.porn:
        return const Color(0xFFE040FB);
      case HabitType.traumaBond:
        return const Color(0xFFFF5252);
    }
  }

  List<Color> get gradient {
    switch (this) {
      case HabitType.cigarettes:
        return [const Color(0xFFFF6B35), const Color(0xFFFF8F65)];
      case HabitType.weed:
        return [const Color(0xFF4CAF50), const Color(0xFF81C784)];
      case HabitType.porn:
        return [const Color(0xFFE040FB), const Color(0xFFEA80FC)];
      case HabitType.traumaBond:
        return [const Color(0xFFFF5252), const Color(0xFFFF8A80)];
    }
  }
}

class Habit {
  final String id;
  final HabitType type;
  final DateTime quitDate;
  final DateTime? relapseDate;
  final int relapseCount;
  final int longestStreakMinutes;

  Habit({
    required this.id,
    required this.type,
    required this.quitDate,
    this.relapseDate,
    this.relapseCount = 0,
    this.longestStreakMinutes = 0,
  });

  Duration get currentStreak {
    return DateTime.now().difference(quitDate);
  }

  int get currentStreakMinutes {
    return currentStreak.inMinutes;
  }

  int get currentStreakDays {
    return currentStreak.inDays;
  }

  double get currentStreakHours {
    return currentStreak.inMinutes / 60.0;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.index,
      'quitDate': quitDate.toIso8601String(),
      'relapseDate': relapseDate?.toIso8601String(),
      'relapseCount': relapseCount,
      'longestStreakMinutes': longestStreakMinutes,
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'] as String,
      type: HabitType.values[map['type'] as int],
      quitDate: DateTime.parse(map['quitDate'] as String),
      relapseDate: map['relapseDate'] != null
          ? DateTime.parse(map['relapseDate'] as String)
          : null,
      relapseCount: map['relapseCount'] as int? ?? 0,
      longestStreakMinutes: map['longestStreakMinutes'] as int? ?? 0,
    );
  }

  Habit copyWith({
    String? id,
    HabitType? type,
    DateTime? quitDate,
    DateTime? relapseDate,
    int? relapseCount,
    int? longestStreakMinutes,
  }) {
    return Habit(
      id: id ?? this.id,
      type: type ?? this.type,
      quitDate: quitDate ?? this.quitDate,
      relapseDate: relapseDate ?? this.relapseDate,
      relapseCount: relapseCount ?? this.relapseCount,
      longestStreakMinutes: longestStreakMinutes ?? this.longestStreakMinutes,
    );
  }
}
