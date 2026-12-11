import 'package:flutter/material.dart';
import '../state/giglog_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/concert_poster_card.dart';
import '../widgets/gig_buttons.dart';
import '../widgets/gig_section_header.dart';
import '../widgets/gig_states.dart';
import 'concert_details_screen.dart';
import 'concert_journal_screen.dart';

/// 8. Concert Archive Screen — Personal attended gigs timeline with stats summary,
/// year filter chips, ticket-stub rows, and direct journal access.
class ConcertArchiveScreen extends StatefulWidget {
  const ConcertArchiveScreen({super.key, required this.onExploreTap});

  final VoidCallback onExploreTap;

  @override
  State<ConcertArchiveScreen> createState() => _ConcertArchiveScreenState();
}

class _ConcertArchiveScreenState extends State<ConcertArchiveScreen> {
  String _selectedYear = 'All';

  @override
  Widget build(BuildContext context) {
    final state = GigLogScope.of(context);
    final horizontal = AppSpacing.horizontalPadding(context);
    final attended = state.archivedConcerts;

    final years = <String>{
      'All',
      ...attended.map((c) => c.year.toString()),
    }.toList();

    final filtered = _selectedYear == 'All'
        ? attended
        : attended.where((c) => c.year.toString() == _selectedYear).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(horizontal, 16, horizontal, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PAST GIGS', style: AppTypography.labelCaps),
                        const SizedBox(height: 4),
                        Text(
                          'Concert Archive',
                          style: AppTypography.displayMedium,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ConcertJournalScreen(),
                        ),
                      );
                    },
                    tooltip: 'Open Journal',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.violetTint,
                      side: const BorderSide(color: AppColors.borderStrong),
                    ),
                    icon: const Icon(
                      Icons.auto_stories_outlined,
                      size: 20,
                      color: AppColors.violetMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (attended.isNotEmpty) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      _ArchiveStat(
                        value: '${attended.length}',
                        label: 'Shows',
                      ),
                      const _VerticalRule(),
                      _ArchiveStat(
                        value: '${state.uniqueVenueCount}',
                        label: 'Venues',
                      ),
                      const _VerticalRule(),
                      _ArchiveStat(
                        value: '${state.uniqueCityCount}',
                        label: 'Cities',
                      ),
                      const _VerticalRule(),
                      _ArchiveStat(
                        value: '${state.journalEntries.length}',
                        label: 'Logged',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: horizontal),
                  itemCount: years.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, index) {
                    final year = years[index];
                    return GigFilterChip(
                      label: year,
                      selected: _selectedYear == year,
                      onTap: () => setState(() => _selectedYear = year),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
            ],
            Expanded(
              child: attended.isEmpty
                  ? EmptyStateView(
                      icon: Icons.confirmation_number_outlined,
                      title: 'No Concerts Archived Yet',
                      subtitle:
                          'Mark an upcoming show as attended to start building your lifetime ticket stub wall.',
                      actionLabel: 'Browse Shows',
                      onAction: widget.onExploreTap,
                    )
                  : ListView.separated(
                      padding: EdgeInsets.fromLTRB(
                        horizontal,
                        4,
                        horizontal,
                        AppSpacing.bottomNavClearance,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final concert = filtered[index];
                        final journal = state.journalFor(concert.id);
                        return ConcertRowCard(
                          concert: concert,
                          heroPrefix: 'archive',
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ConcertDetailsScreen(
                                  concertId: concert.id,
                                  heroPrefix: 'archive',
                                ),
                              ),
                            );
                          },
                          subtitleBadge: Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              GigBadge(label: concert.genre),
                              if (journal != null)
                                GigBadge(
                                  label: '${journal.rating}.0 ★ Journaled',
                                  accentColor: AppColors.success,
                                )
                              else
                                const GigBadge(
                                  label: 'Add Note',
                                  accentColor: AppColors.textSecondary,
                                ),
                            ],
                          ),
                          trailing: IconButton(
                            tooltip: journal != null
                                ? 'Edit journal note'
                                : 'Write journal note',
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ConcertJournalScreen(
                                    initialConcertId: concert.id,
                                  ),
                                ),
                              );
                            },
                            icon: Icon(
                              journal != null
                                  ? Icons.edit_note_rounded
                                  : Icons.note_add_outlined,
                              color: AppColors.violetMuted,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArchiveStat extends StatelessWidget {
  const _ArchiveStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: AppTypography.numericStat),
          const SizedBox(height: 2),
          Text(
            label.toUpperCase(),
            style: AppTypography.labelCaps.copyWith(
              fontSize: 9.5,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalRule extends StatelessWidget {
  const _VerticalRule();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 30,
      color: AppColors.border,
    );
  }
}
