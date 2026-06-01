import 'package:flutter/material.dart';

class Milestone {
  final String id;
  final String title;
  final String description;
  final String detail;
  final Duration timeRequired;
  final IconData icon;
  final int xpReward;
  final String category; // 'health', 'mental', 'risk', 'social'

  const Milestone({
    required this.id,
    required this.title,
    required this.description,
    required this.detail,
    required this.timeRequired,
    required this.icon,
    this.xpReward = 50,
    this.category = 'health',
  });

  bool isUnlocked(Duration currentStreak) {
    return currentStreak >= timeRequired;
  }

  double progress(Duration currentStreak) {
    if (isUnlocked(currentStreak)) return 1.0;
    return currentStreak.inMinutes / timeRequired.inMinutes;
  }
}

class WithdrawalPhase {
  final String name;
  final String description;
  final String howYouFeel;
  final String tips;
  final Duration startTime;
  final Duration endTime;
  final IconData icon;
  final Color color;
  final bool isHardest;

  const WithdrawalPhase({
    required this.name,
    required this.description,
    required this.howYouFeel,
    required this.tips,
    required this.startTime,
    required this.endTime,
    required this.icon,
    required this.color,
    this.isHardest = false,
  });

  bool isActive(Duration currentStreak) {
    return currentStreak >= startTime && currentStreak < endTime;
  }

  bool isComplete(Duration currentStreak) {
    return currentStreak >= endTime;
  }

  double progress(Duration currentStreak) {
    if (isComplete(currentStreak)) return 1.0;
    if (currentStreak < startTime) return 0.0;
    final elapsed = currentStreak - startTime;
    final total = endTime - startTime;
    return elapsed.inMinutes / total.inMinutes;
  }
}
