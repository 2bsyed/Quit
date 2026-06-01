import 'package:flutter/material.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final int xpReward;
  final String category; // 'streak', 'recovery', 'willpower', 'meta'
  final bool Function(Map<String, dynamic> stats) checkUnlock;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.xpReward = 100,
    required this.category,
    required this.checkUnlock,
  });
}

class UnlockedAchievement {
  final String achievementId;
  final DateTime unlockedAt;

  UnlockedAchievement({
    required this.achievementId,
    required this.unlockedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'achievementId': achievementId,
      'unlockedAt': unlockedAt.toIso8601String(),
    };
  }

  factory UnlockedAchievement.fromMap(Map<String, dynamic> map) {
    return UnlockedAchievement(
      achievementId: map['achievementId'] as String,
      unlockedAt: DateTime.parse(map['unlockedAt'] as String),
    );
  }
}
