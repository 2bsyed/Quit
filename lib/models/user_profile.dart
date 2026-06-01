class UserProfile {
  final String name;
  final int xp;
  final int level;
  final int hp;
  final int maxHp;
  final int totalDaysClean;
  final int achievementsEarned;

  UserProfile({
    this.name = 'Warrior',
    this.xp = 0,
    this.level = 1,
    this.hp = 100,
    this.maxHp = 100,
    this.totalDaysClean = 0,
    this.achievementsEarned = 0,
  });

  int get xpForNextLevel => level * 100 + 50;

  double get xpProgress => xp / xpForNextLevel;

  double get hpPercent => hp / maxHp;

  String get title {
    if (level <= 5) return 'Novice Warrior';
    if (level <= 10) return 'Apprentice';
    if (level <= 20) return 'Journeyman';
    if (level <= 30) return 'Veteran';
    if (level <= 40) return 'Champion';
    if (level <= 50) return 'Hero';
    if (level <= 60) return 'Legend';
    if (level <= 75) return 'Mythic';
    if (level <= 90) return 'Ascended';
    return 'Quit Master';
  }

  String get avatarStage {
    if (level <= 5) return 'novice';
    if (level <= 15) return 'apprentice';
    if (level <= 30) return 'warrior';
    if (level <= 60) return 'hero';
    return 'legend';
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'xp': xp,
      'level': level,
      'hp': hp,
      'maxHp': maxHp,
      'totalDaysClean': totalDaysClean,
      'achievementsEarned': achievementsEarned,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      name: map['name'] as String? ?? 'Warrior',
      xp: map['xp'] as int? ?? 0,
      level: map['level'] as int? ?? 1,
      hp: map['hp'] as int? ?? 100,
      maxHp: map['maxHp'] as int? ?? 100,
      totalDaysClean: map['totalDaysClean'] as int? ?? 0,
      achievementsEarned: map['achievementsEarned'] as int? ?? 0,
    );
  }

  UserProfile copyWith({
    String? name,
    int? xp,
    int? level,
    int? hp,
    int? maxHp,
    int? totalDaysClean,
    int? achievementsEarned,
  }) {
    return UserProfile(
      name: name ?? this.name,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      hp: hp ?? this.hp,
      maxHp: maxHp ?? this.maxHp,
      totalDaysClean: totalDaysClean ?? this.totalDaysClean,
      achievementsEarned: achievementsEarned ?? this.achievementsEarned,
    );
  }
}
