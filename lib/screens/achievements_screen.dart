import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../providers/habit_provider.dart';
import '../data/achievements_data.dart';
import '../models/achievement.dart';
import '../widgets/widgets.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, provider, _) {
        final unlockedIds = provider.unlockedIds;
        final allAchievements = AchievementsData.all;

        // Group by category
        final categories = <String, List<Achievement>>{};
        for (final a in allAchievements) {
          categories.putIfAbsent(a.category, () => []).add(a);
        }

        final categoryNames = {
          'streak': '🔥 Streak',
          'willpower': '💪 Willpower',
          'recovery': '💚 Recovery',
          'meta': '⭐ Meta',
        };

        return SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ACHIEVEMENTS',
                        style: GoogleFonts.pressStart2p(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${unlockedIds.length} / ${allAchievements.length} unlocked',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Progress bar
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final progress = allAchievements.isNotEmpty
                                ? unlockedIds.length / allAchievements.length
                                : 0.0;
                            return Stack(
                              children: [
                                Container(
                                  width: constraints.maxWidth * progress,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: AppColors.legendaryGradient,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              ...categories.entries.map((entry) {
                final categoryLabel = categoryNames[entry.key] ?? entry.key;
                final achievements = entry.value;

                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          categoryLabel,
                          style: GoogleFonts.pressStart2p(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.9,
                          ),
                          itemCount: achievements.length,
                          itemBuilder: (context, index) {
                            final a = achievements[index];
                            final isUnlocked = unlockedIds.contains(a.id);
                            return AchievementBadge(
                              icon: a.icon,
                              title: a.title,
                              color: a.color,
                              isUnlocked: isUnlocked,
                              onTap: () => _showAchievementDetail(context, a, isUnlocked, provider),
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                );
              }),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        );
      },
    );
  }

  void _showAchievementDetail(BuildContext context, Achievement a, bool isUnlocked, HabitProvider provider) {
    DateTime? unlockedAt;
    if (isUnlocked) {
      try {
        final record = provider.unlockedAchievements.firstWhere(
          (u) => u.achievementId == a.id,
        );
        unlockedAt = record.unlockedAt;
      } catch (_) {}
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: isUnlocked ? a.color.withValues(alpha: 0.2) : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isUnlocked ? a.color : AppColors.surfaceLight,
                    width: 2,
                  ),
                  boxShadow: isUnlocked
                      ? [BoxShadow(color: a.color.withValues(alpha: 0.4), blurRadius: 16)]
                      : null,
                ),
                child: Icon(
                  a.icon,
                  size: 36,
                  color: isUnlocked ? a.color : AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                a.title,
                style: GoogleFonts.pressStart2p(
                  fontSize: 12,
                  color: isUnlocked ? a.color : AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                a.description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: isUnlocked ? AppColors.textSecondary : AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, size: 16, color: AppColors.gold),
                  const SizedBox(width: 4),
                  Text(
                    '+${a.xpReward} XP',
                    style: const TextStyle(fontSize: 14, color: AppColors.gold, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              if (isUnlocked && unlockedAt != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Earned on ${unlockedAt.day}/${unlockedAt.month}/${unlockedAt.year}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
              if (!isUnlocked) ...[
                const SizedBox(height: 8),
                Text(
                  '🔒 Keep going to unlock this!',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
