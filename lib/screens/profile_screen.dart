import 'package:flutter/material.dart';
import '../state/giglog_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/gig_buttons.dart';
import '../widgets/gig_section_header.dart';
import 'concert_journal_screen.dart';
import 'login_screen.dart';

/// 10. Profile Screen — Listener passport, live stats, Sound DNA breakdown,
/// journal/archive shortcuts, preferences, and sign out.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.onNavigateTab,
  });

  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final state = GigLogScope.of(context);
    final user = state.user;
    final horizontal = AppSpacing.horizontalPadding(context);
    final breakdown = state.genreBreakdown;
    final totalTagged =
        breakdown.values.fold<int>(0, (sum, count) => sum + count);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            horizontal,
            16,
            horizontal,
            AppSpacing.bottomNavClearance,
          ),
          children: [
            Text('PASSPORT', style: AppTypography.labelCaps),
            const SizedBox(height: 4),
            Text('Profile', style: AppTypography.displayMedium),
            const SizedBox(height: 20),

            // Listener Identity Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF28134D),
                    AppColors.surfaceElevated,
                  ],
                ),
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                border: Border.all(color: AppColors.borderStrong),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryButtonGradient,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          user.initials,
                          style: AppTypography.headlineLarge,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.name, style: AppTypography.headlineMedium),
                            const SizedBox(height: 2),
                            Text(
                              '${user.handle} • ${user.city}',
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.violetSoft,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Member since ${user.memberSince}',
                              style: AppTypography.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(user.bio, style: AppTypography.bodyMedium),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: user.favoriteGenres
                        .map((g) => GigBadge(label: g))
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Live Activity Counters
            Row(
              children: [
                _StatTile(
                  value: '${state.wishlistConcerts.length}',
                  label: 'Wishlist',
                  onTap: () => onNavigateTab(2),
                ),
                const SizedBox(width: 10),
                _StatTile(
                  value: '${state.archivedConcerts.length}',
                  label: 'Attended',
                  onTap: () => onNavigateTab(3),
                ),
                const SizedBox(width: 10),
                _StatTile(
                  value: '${state.journalEntries.length}',
                  label: 'Journals',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ConcertJournalScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 26),

            // Sound DNA Breakdown
            const GigSectionHeader(
              eyebrow: 'Taste Profile',
              title: 'Live Sound DNA',
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                border: Border.all(color: AppColors.border),
              ),
              child: breakdown.isEmpty
                  ? Text(
                      'Bookmark or attend shows to generate your Sound DNA.',
                      style: AppTypography.bodyMedium,
                    )
                  : Column(
                      children: breakdown.entries.take(4).map((entry) {
                        final ratio = totalTagged == 0
                            ? 0.0
                            : entry.value / totalTagged;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    entry.key,
                                    style: AppTypography.titleMedium,
                                  ),
                                  Text(
                                    '${entry.value} shows',
                                    style: AppTypography.bodySmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 7,
                                  backgroundColor: AppColors.surfaceHighlight,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                    AppColors.violetAccent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
            const SizedBox(height: 26),

            // Shortcuts & Preferences
            const GigSectionHeader(
              eyebrow: 'Workspace',
              title: 'Memories & Preferences',
            ),
            const SizedBox(height: 12),
            Material(
              color: AppColors.surfaceElevated,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                side: const BorderSide(color: AppColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.auto_stories_outlined,
                      color: AppColors.violetMuted,
                    ),
                    title: const Text('Concert Journal'),
                    subtitle: Text(
                      '${state.journalEntries.length} memories saved',
                      style: AppTypography.bodySmall,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ConcertJournalScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: state.priceAlertsEnabled,
                    activeThumbColor: AppColors.violetAccent,
                    secondary: const Icon(
                      Icons.notifications_active_outlined,
                      color: AppColors.violetMuted,
                    ),
                    title: const Text('Low-Ticket & Drop Alerts'),
                    subtitle: Text(
                      'Notify when wishlisted shows run low',
                      style: AppTypography.bodySmall,
                    ),
                    onChanged: state.togglePriceAlerts,
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: state.setlistSpoilersHidden,
                    activeThumbColor: AppColors.violetAccent,
                    secondary: const Icon(
                      Icons.visibility_off_outlined,
                      color: AppColors.violetMuted,
                    ),
                    title: const Text('Hide Upcoming Setlists'),
                    subtitle: Text(
                      'Avoid spoilers before show night',
                      style: AppTypography.bodySmall,
                    ),
                    onChanged: state.toggleSetlistSpoilers,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.hourglass_top_rounded,
                      color: AppColors.violetMuted,
                    ),
                    title: const Text('Preview Loading Skeleton'),
                    subtitle: Text(
                      'Triggers shimmer state on Home & Discover',
                      style: AppTypography.bodySmall,
                    ),
                    onTap: () {
                      state.triggerLoadingPreview();
                      onNavigateTab(0);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            GigSecondaryButton(
              label: 'Sign Out',
              icon: Icons.logout_rounded,
              onPressed: () {
                state.signOut();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute<void>(
                    builder: (_) => const LoginScreen(),
                  ),
                  (_) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    required this.onTap,
  });

  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Text(value, style: AppTypography.numericStat),
                const SizedBox(height: 4),
                Text(
                  label.toUpperCase(),
                  style: AppTypography.labelCaps.copyWith(
                    fontSize: 9.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
