import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../theme/app_colors.dart';
import '../providers/habit_provider.dart';
import '../services/gamification_service.dart';
import '../models/habit.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _selectedHabitIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, provider, _) {
        final habits = provider.habits;
        if (habits.isEmpty) {
          return _buildEmpty();
        }

        if (_selectedHabitIndex >= habits.length) {
          _selectedHabitIndex = 0;
        }
        final habit = habits[_selectedHabitIndex];
        final milestones = GamificationService.getMilestonesForHabit(habit.type);
        final streak = habit.currentStreak;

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
                        'RECOVERY',
                        style: GoogleFonts.pressStart2p(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Track your body & mind healing',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Habit selector tabs
                      if (habits.length > 1)
                        SizedBox(
                          height: 44,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: habits.length,
                            itemBuilder: (context, index) {
                              final h = habits[index];
                              final isSelected = index == _selectedHabitIndex;
                              return GestureDetector(
                                onTap: () => setState(() => _selectedHabitIndex = index),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? h.type.color.withValues(alpha: 0.2)
                                        : AppColors.cardBg,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected ? h.type.color : AppColors.surfaceLight,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(h.type.icon, size: 18, color: isSelected ? h.type.color : AppColors.textMuted),
                                      const SizedBox(width: 6),
                                      Text(
                                        h.type.shortName,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: isSelected ? h.type.color : AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Milestones list
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final m = milestones[index];
                      final unlocked = m.isUnlocked(streak);
                      final progress = m.progress(streak).clamp(0.0, 1.0);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Timeline line
                            Column(
                              children: [
                                CircularPercentIndicator(
                                  radius: 20,
                                  lineWidth: 3,
                                  percent: progress,
                                  progressColor: unlocked ? habit.type.color : AppColors.textMuted,
                                  backgroundColor: AppColors.surfaceLight,
                                  center: Icon(
                                    unlocked ? Icons.check : m.icon,
                                    size: 16,
                                    color: unlocked ? habit.type.color : AppColors.textMuted,
                                  ),
                                ),
                                if (index < milestones.length - 1)
                                  Container(
                                    width: 2,
                                    height: 40,
                                    color: unlocked
                                        ? habit.type.color.withValues(alpha: 0.3)
                                        : AppColors.surfaceLight,
                                  ),
                              ],
                            ),
                            const SizedBox(width: 16),

                            // Content
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: unlocked
                                      ? habit.type.color.withValues(alpha: 0.08)
                                      : AppColors.cardBg,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: unlocked
                                        ? habit.type.color.withValues(alpha: 0.25)
                                        : AppColors.surfaceLight,
                                  ),
                                  boxShadow: unlocked
                                      ? [BoxShadow(
                                          color: habit.type.color.withValues(alpha: 0.1),
                                          blurRadius: 8,
                                        )]
                                      : null,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            m.title,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: unlocked
                                                  ? AppColors.textPrimary
                                                  : AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                        if (unlocked)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.success.withValues(alpha: 0.2),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: const Text(
                                              '✓ UNLOCKED',
                                              style: TextStyle(fontSize: 8, color: AppColors.success, fontWeight: FontWeight.bold),
                                            ),
                                          )
                                        else
                                          Text(
                                            '${(progress * 100).toInt()}%',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: habit.type.color,
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      m.description,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: unlocked ? AppColors.textSecondary : AppColors.textMuted,
                                        height: 1.4,
                                      ),
                                    ),
                                    if (unlocked) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        m.detail,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textMuted,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(Icons.star, size: 12, color: AppColors.gold),
                                        const SizedBox(width: 4),
                                        Text(
                                          '+${m.xpReward} XP',
                                          style: const TextStyle(fontSize: 10, color: AppColors.gold, fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                    if (!unlocked) ...[
                                      const SizedBox(height: 8),
                                      LinearPercentIndicator(
                                        lineHeight: 4,
                                        percent: progress,
                                        backgroundColor: AppColors.surfaceLight,
                                        progressColor: habit.type.color.withValues(alpha: 0.5),
                                        barRadius: const Radius.circular(2),
                                        padding: EdgeInsets.zero,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    childCount: milestones.length,
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.show_chart, size: 64, color: AppColors.textMuted.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text(
            'No habits to track yet',
            style: GoogleFonts.inter(fontSize: 16, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
