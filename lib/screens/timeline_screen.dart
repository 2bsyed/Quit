import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../theme/app_colors.dart';
import '../providers/habit_provider.dart';
import '../services/gamification_service.dart';
import '../models/habit.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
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
        final phases = GamificationService.getPhasesForHabit(habit.type);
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
                        'TIMELINE',
                        style: GoogleFonts.pressStart2p(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Withdrawal & recovery phases',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Habit selector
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

              // Phases
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final phase = phases[index];
                      final isActive = phase.isActive(streak);
                      final isComplete = phase.isComplete(streak);
                      final progress = phase.progress(streak).clamp(0.0, 1.0);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Status indicator
                            Column(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: isComplete
                                        ? AppColors.success.withValues(alpha: 0.2)
                                        : isActive
                                            ? phase.color.withValues(alpha: 0.2)
                                            : AppColors.surfaceLight,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isComplete
                                          ? AppColors.success
                                          : isActive
                                              ? phase.color
                                              : AppColors.surfaceLight,
                                      width: isActive ? 2 : 1,
                                    ),
                                  ),
                                  child: Icon(
                                    isComplete ? Icons.check : phase.icon,
                                    size: 18,
                                    color: isComplete
                                        ? AppColors.success
                                        : isActive
                                            ? phase.color
                                            : AppColors.textMuted,
                                  ),
                                ),
                                if (index < phases.length - 1)
                                  Container(
                                    width: 2,
                                    height: isActive ? 200 : 60,
                                    margin: const EdgeInsets.symmetric(vertical: 4),
                                    color: isComplete
                                        ? AppColors.success.withValues(alpha: 0.3)
                                        : AppColors.surfaceLight,
                                  ),
                              ],
                            ),
                            const SizedBox(width: 16),

                            // Phase card
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? phase.color.withValues(alpha: 0.08)
                                      : AppColors.cardBg,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isActive
                                        ? phase.color.withValues(alpha: 0.4)
                                        : isComplete
                                            ? AppColors.success.withValues(alpha: 0.2)
                                            : AppColors.surfaceLight,
                                    width: isActive ? 2 : 1,
                                  ),
                                  boxShadow: isActive
                                      ? [BoxShadow(
                                          color: phase.color.withValues(alpha: 0.15),
                                          blurRadius: 12,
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
                                            phase.name,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: isActive ? phase.color : (isComplete ? AppColors.textSecondary : AppColors.textMuted),
                                            ),
                                          ),
                                        ),
                                        if (isActive)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: phase.color.withValues(alpha: 0.2),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              '📍 YOU ARE HERE',
                                              style: TextStyle(fontSize: 8, color: phase.color, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        if (isComplete)
                                          const Text('✅', style: TextStyle(fontSize: 16)),
                                        if (phase.isHardest && !isComplete)
                                          Container(
                                            margin: const EdgeInsets.only(left: 4),
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.danger.withValues(alpha: 0.2),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: const Text(
                                              '⚠️',
                                              style: TextStyle(fontSize: 10),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      phase.description,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isActive ? AppColors.textSecondary : AppColors.textMuted,
                                      ),
                                    ),

                                    if (isActive) ...[
                                      const SizedBox(height: 12),
                                      LinearPercentIndicator(
                                        lineHeight: 6,
                                        percent: progress,
                                        backgroundColor: AppColors.surfaceLight,
                                        progressColor: phase.color,
                                        barRadius: const Radius.circular(3),
                                        padding: EdgeInsets.zero,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${(progress * 100).toInt()}% through this phase',
                                        style: TextStyle(fontSize: 10, color: phase.color),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        '💭 ${phase.howYouFeel}',
                                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
                                      ),
                                      const SizedBox(height: 12),
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceLight,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              '💡 Tips:',
                                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              phase.tips,
                                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, height: 1.5),
                                            ),
                                          ],
                                        ),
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
                    childCount: phases.length,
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
          Icon(Icons.timeline, size: 64, color: AppColors.textMuted.withValues(alpha: 0.3)),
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
