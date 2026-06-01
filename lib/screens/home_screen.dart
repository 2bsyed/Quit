import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme/app_colors.dart';
import '../providers/habit_provider.dart';
import '../widgets/widgets.dart';
import '../models/habit.dart';
import 'habit_detail_screen.dart';
import 'progress_screen.dart';
import 'timeline_screen.dart';
import 'achievements_screen.dart';
import 'profile_screen.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Refresh every 30 seconds to keep XP/stats current
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        context.read<HabitProvider>().refresh();
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _selectedIndex,
        children: const [
          _DashboardTab(),
          ProgressScreen(),
          TimelineScreen(),
          AchievementsScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(
              color: AppColors.primary.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
        ),
        child: NavigationBar(
          backgroundColor: Colors.transparent,
          selectedIndex: _selectedIndex,
          onDestinationSelected: (i) => setState(() => _selectedIndex = i),
          indicatorColor: AppColors.primary.withValues(alpha: 0.2),
          height: 70,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: AppColors.textMuted),
              selectedIcon: Icon(Icons.home, color: AppColors.primary),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.show_chart_outlined, color: AppColors.textMuted),
              selectedIcon: Icon(Icons.show_chart, color: AppColors.primary),
              label: 'Progress',
            ),
            NavigationDestination(
              icon: Icon(Icons.timeline_outlined, color: AppColors.textMuted),
              selectedIcon: Icon(Icons.timeline, color: AppColors.primary),
              label: 'Timeline',
            ),
            NavigationDestination(
              icon: Icon(Icons.emoji_events_outlined, color: AppColors.textMuted),
              selectedIcon: Icon(Icons.emoji_events, color: AppColors.primary),
              label: 'Awards',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline, color: AppColors.textMuted),
              selectedIcon: Icon(Icons.person, color: AppColors.primary),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, provider, _) {
        final profile = provider.profile;
        final habits = provider.habits;

        return ParticleBackground(
          child: SafeArea(
            child: CustomScrollView(
              slivers: [
                // Header with avatar info
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      children: [
                        // Title & Stats
                        Row(
                          children: [
                            // Avatar circle
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: AppColors.xpBarGradient,
                                ),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.4),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  _avatarEmoji(profile.level),
                                  style: const TextStyle(fontSize: 28),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile.title,
                                    style: GoogleFonts.pressStart2p(
                                      fontSize: 11,
                                      color: AppColors.gold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  XpBar(
                                    currentXp: profile.xp,
                                    maxXp: profile.xpForNextLevel,
                                    level: profile.level,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        HpBar(hp: profile.hp, maxHp: profile.maxHp),
                        const SizedBox(height: 20),

                        // Stats row
                        Row(
                          children: [
                            _buildStatChip(Icons.local_fire_department, '${provider.totalStreakDays}', 'Days', AppColors.accent),
                            const SizedBox(width: 12),
                            _buildStatChip(Icons.emoji_events, '${provider.unlockedAchievements.length}', 'Awards', AppColors.gold),
                            const SizedBox(width: 12),
                            _buildStatChip(Icons.shield, '${habits.length}', 'Quests', AppColors.secondary),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Section title
                        Row(
                          children: [
                            const Icon(Icons.whatshot, color: AppColors.accent, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'ACTIVE QUESTS',
                              style: GoogleFonts.pressStart2p(
                                fontSize: 10,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),

                // Habit cards
                if (habits.isEmpty)
                  SliverToBoxAdapter(
                    child: _buildEmptyState(context),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final habit = habits[index];
                          return HabitCard(
                            habit: habit,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => HabitDetailScreen(habit: habit),
                                ),
                              );
                            },
                          );
                        },
                        childCount: habits.length,
                      ),
                    ),
                  ),

                // Add new quest button
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: _buildAddButton(context, provider),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatChip(IconData icon, String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(Icons.shield, size: 64, color: AppColors.primary.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(
              'No active quests',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add a habit to start your quest!',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton(BuildContext context, HabitProvider provider) {
    // Find habits not yet tracked
    final trackedTypes = provider.habits.map((h) => h.type).toSet();
    final availableTypes = HabitType.values.where((t) => !trackedTypes.contains(t)).toList();

    if (availableTypes.isEmpty) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () {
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ADD NEW QUEST',
                    style: GoogleFonts.pressStart2p(
                      fontSize: 12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...availableTypes.map((type) {
                    return ListTile(
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: type.gradient),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(type.icon, color: Colors.white),
                      ),
                      title: Text(type.displayName, style: const TextStyle(color: AppColors.textPrimary)),
                      subtitle: Text(type.subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      onTap: () {
                        provider.addHabit(type, DateTime.now());
                        Navigator.of(ctx).pop();
                      },
                    );
                  }),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline, color: AppColors.primary, size: 24),
            const SizedBox(width: 8),
            Text(
              'Add New Quest',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _avatarEmoji(int level) {
    if (level <= 5) return '🗡️';
    if (level <= 15) return '⚔️';
    if (level <= 30) return '🛡️';
    if (level <= 60) return '🔮';
    return '👑';
  }
}
