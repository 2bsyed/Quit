import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../theme/app_colors.dart';
import '../models/habit.dart';
import '../models/milestone.dart';
import '../providers/habit_provider.dart';
import '../services/gamification_service.dart';
import '../widgets/widgets.dart';

class HabitDetailScreen extends StatelessWidget {
  final Habit habit;

  const HabitDetailScreen({super.key, required this.habit});

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, provider, _) {
        // Get fresh habit data
        final currentHabit = provider.habits.firstWhere(
          (h) => h.id == habit.id,
          orElse: () => habit,
        );
        final milestones = GamificationService.getMilestonesForHabit(currentHabit.type);
        final phases = GamificationService.getPhasesForHabit(currentHabit.type);
        final streak = currentHabit.currentStreak;

        // Find current phase
        WithdrawalPhase? currentPhase;
        for (final phase in phases) {
          if (phase.isActive(streak)) {
            currentPhase = phase;
            break;
          }
        }
        // If past all phases, use the last one
        currentPhase ??= phases.last;

        // Find next milestone
        Milestone? nextMilestone;
        for (final m in milestones) {
          if (!m.isUnlocked(streak)) {
            nextMilestone = m;
            break;
          }
        }

        final unlockedCount = milestones.where((m) => m.isUnlocked(streak)).length;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
              onPressed: () => Navigator.pop(context),
            ),
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(currentHabit.type.icon, color: currentHabit.type.color, size: 20),
                const SizedBox(width: 8),
                Text(
                  currentHabit.type.shortName,
                  style: GoogleFonts.pressStart2p(
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Big streak counter
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        currentHabit.type.color.withValues(alpha: 0.15),
                        AppColors.cardBg,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: currentHabit.type.color.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'TIME FREE',
                        style: GoogleFonts.pressStart2p(
                          fontSize: 10,
                          color: currentHabit.type.color,
                          letterSpacing: 3,
                        ),
                      ),
                      const SizedBox(height: 16),
                      StreakCounter(
                        quitDate: currentHabit.quitDate,
                        accentColor: currentHabit.type.color,
                        large: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Current Phase
                _buildSectionTitle('CURRENT PHASE', Icons.psychology),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: currentPhase.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: currentPhase.color.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: currentPhase.color.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(currentPhase.icon, color: currentPhase.color, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      currentPhase.name,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: currentPhase.color,
                                      ),
                                    ),
                                    if (currentPhase.isHardest) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.danger.withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          '⚠️ HARDEST',
                                          style: TextStyle(fontSize: 9, color: AppColors.danger, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  currentPhase.description,
                                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Phase progress bar
                      LinearPercentIndicator(
                        lineHeight: 6,
                        percent: currentPhase.progress(streak).clamp(0.0, 1.0),
                        backgroundColor: AppColors.surfaceLight,
                        linearGradient: LinearGradient(
                          colors: [currentPhase.color, currentPhase.color.withValues(alpha: 0.6)],
                        ),
                        barRadius: const Radius.circular(3),
                        padding: EdgeInsets.zero,
                      ),
                      const SizedBox(height: 16),

                      // How You Feel
                      Text(
                        '💭 How you might feel:',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currentPhase.howYouFeel,
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
                      ),
                      const SizedBox(height: 16),

                      // Tips
                      Text(
                        '💡 Tips for this phase:',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currentPhase.tips,
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Next Milestone
                if (nextMilestone != null) ...[
                  _buildSectionTitle('NEXT MILESTONE', Icons.flag),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.surfaceLight),
                    ),
                    child: Row(
                      children: [
                        CircularPercentIndicator(
                          radius: 32,
                          lineWidth: 4,
                          percent: nextMilestone.progress(streak).clamp(0.0, 1.0),
                          progressColor: currentHabit.type.color,
                          backgroundColor: AppColors.surfaceLight,
                          center: Icon(nextMilestone.icon, color: currentHabit.type.color, size: 24),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nextMilestone.title,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                nextMilestone.description,
                                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '🏆 +${nextMilestone.xpReward} XP',
                                style: TextStyle(fontSize: 11, color: AppColors.gold, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                // Milestone progress
                _buildSectionTitle('RECOVERY ($unlockedCount/${milestones.length})', Icons.auto_awesome),
                const SizedBox(height: 12),
                ...milestones.take(6).map((m) => _buildMilestoneRow(m, streak, currentHabit.type.color)),

                const SizedBox(height: 32),

                // Relapse button
                Center(
                  child: TextButton.icon(
                    onPressed: () => _showRelapseDialog(context, currentHabit),
                    icon: const Icon(Icons.replay, color: AppColors.danger, size: 16),
                    label: const Text(
                      'I relapsed',
                      style: TextStyle(color: AppColors.danger, fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.pressStart2p(
            fontSize: 9,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildMilestoneRow(Milestone m, Duration streak, Color color) {
    final unlocked = m.isUnlocked(streak);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: unlocked ? color.withValues(alpha: 0.1) : AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: unlocked ? color.withValues(alpha: 0.3) : AppColors.surfaceLight,
        ),
      ),
      child: Row(
        children: [
          Icon(
            unlocked ? Icons.check_circle : m.icon,
            color: unlocked ? color : AppColors.textMuted,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              m.title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: unlocked ? AppColors.textPrimary : AppColors.textMuted,
              ),
            ),
          ),
          if (unlocked)
            const Text('✅', style: TextStyle(fontSize: 14))
          else
            Text(
              '${(m.progress(streak) * 100).toInt()}%',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
        ],
      ),
    );
  }

  void _showRelapseDialog(BuildContext context, Habit habit) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber, color: AppColors.danger),
            const SizedBox(width: 8),
            Text(
              'Relapse',
              style: GoogleFonts.pressStart2p(fontSize: 12, color: AppColors.danger),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your streak will reset and you\'ll lose 30 HP.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                '💪 Remember: Relapsing doesn\'t erase your progress. Every day clean still healed your body. Get back up, warrior!',
                style: TextStyle(fontSize: 12, color: AppColors.success, height: 1.4),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<HabitProvider>().relapse(habit.id);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Reset Streak', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
