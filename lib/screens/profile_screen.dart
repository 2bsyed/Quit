import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../providers/habit_provider.dart';
import '../models/habit.dart';
import '../widgets/widgets.dart';
import 'onboarding_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, provider, _) {
        final profile = provider.profile;
        final habits = provider.habits;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 16),

                // Avatar + title
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: AppColors.xpBarGradient,
                    ),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.5),
                        blurRadius: 24,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      _avatarEmoji(profile.level),
                      style: const TextStyle(fontSize: 48),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  profile.title,
                  style: GoogleFonts.pressStart2p(
                    fontSize: 14,
                    color: AppColors.gold,
                  ),
                ),
                const SizedBox(height: 24),

                // XP & HP
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.surfaceLight),
                  ),
                  child: Column(
                    children: [
                      XpBar(
                        currentXp: profile.xp,
                        maxXp: profile.xpForNextLevel,
                        level: profile.level,
                      ),
                      const SizedBox(height: 16),
                      HpBar(hp: profile.hp, maxHp: profile.maxHp),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Stats grid
                Row(
                  children: [
                    _buildStatCard('Total Days\nClean', '${profile.totalDaysClean}', Icons.calendar_today, AppColors.secondary),
                    const SizedBox(width: 12),
                    _buildStatCard('Active\nQuests', '${habits.length}', Icons.shield, AppColors.primary),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildStatCard('Achievements\nEarned', '${provider.unlockedAchievements.length}', Icons.emoji_events, AppColors.gold),
                    const SizedBox(width: 12),
                    _buildStatCard('Total\nRelapses', '${habits.fold(0, (sum, h) => sum + h.relapseCount)}', Icons.replay, AppColors.danger),
                  ],
                ),
                const SizedBox(height: 24),

                // Reminders
                _buildRemindersSection(context, provider),
                const SizedBox(height: 24),

                // Habit list
                if (habits.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'YOUR QUESTS',
                      style: GoogleFonts.pressStart2p(
                        fontSize: 10,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...habits.map((h) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: h.type.color.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        Icon(h.type.icon, color: h.type.color, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                h.type.displayName,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '${h.currentStreakDays} days',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: h.type.color,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 20),
                          onPressed: () => _confirmRemoveHabit(context, h.id, h.type.displayName, provider),
                        ),
                      ],
                    ),
                  )),
                ],

                const SizedBox(height: 32),

                // Reset button
                TextButton.icon(
                  onPressed: () => _confirmReset(context, provider),
                  icon: const Icon(Icons.warning_amber, color: AppColors.danger, size: 18),
                  label: const Text(
                    'Reset All Data',
                    style: TextStyle(color: AppColors.danger, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 24),

                // App info
                Text(
                  'QuitQuest v1.0',
                  style: GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted),
                ),
                Text(
                  'Your quest to freedom',
                  style: GoogleFonts.inter(fontSize: 11, color: AppColors.textMuted),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textMuted,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmRemoveHabit(BuildContext context, String habitId, String name, HabitProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Remove Quest?', style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          'Remove "$name"? Your streak data will be lost.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              provider.removeHabit(habitId);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Remove', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context, HabitProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.warning, color: AppColors.danger),
            const SizedBox(width: 8),
            Text('Reset ALL Data?', style: GoogleFonts.pressStart2p(fontSize: 10, color: AppColors.danger)),
          ],
        ),
        content: const Text(
          'This will delete all your habits, progress, achievements, and profile data. This cannot be undone!',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              provider.resetAll();
              Navigator.pop(ctx);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Reset Everything', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildRemindersSection(BuildContext context, HabitProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'DAILY REMINDERS',
              style: GoogleFonts.pressStart2p(
                fontSize: 10,
                color: AppColors.textPrimary,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle, color: AppColors.primary),
              onPressed: () => _showAddReminderDialog(context, provider),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (provider.reminders.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'No reminders set. Add one to stay motivated!',
              style: GoogleFonts.inter(fontSize: 13, color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
          )
        else
          ...provider.reminders.map((r) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.surfaceLight),
              ),
              child: Row(
                children: [
                  Icon(Icons.notifications_active, color: AppColors.primary, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.time.format(context),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          r.title,
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 20),
                    onPressed: () => provider.removeReminder(r.id),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  void _showAddReminderDialog(BuildContext context, HabitProvider provider) async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              surface: AppColors.surface,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (time != null && context.mounted) {
      // Pick a random motivational message
      final messages = [
        {'title': 'Stay Strong! 💪', 'body': 'Remember why you started. Every second counts!'},
        {'title': 'Keep Going! 🔥', 'body': 'Your future self will thank you for today.'},
        {'title': 'Warrior Check-in ⚔️', 'body': 'How are you holding up? Stay focused on the quest.'},
        {'title': 'Healing in Progress 💚', 'body': 'Your body and mind are improving every day.'},
      ];
      final msg = messages[DateTime.now().millisecondsSinceEpoch % messages.length];
      
      provider.addReminder(time, msg['title']!, msg['body']!);
    }
  }

  String _avatarEmoji(int level) {
    if (level <= 5) return '🗡️';
    if (level <= 15) return '⚔️';
    if (level <= 30) return '🛡️';
    if (level <= 60) return '🔮';
    return '👑';
  }
}
