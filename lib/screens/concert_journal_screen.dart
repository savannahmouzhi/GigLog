import 'package:flutter/material.dart';
import '../data/mock_concerts.dart';
import '../models/concert.dart';
import '../state/giglog_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/gig_buttons.dart';
import '../widgets/gig_inputs.dart';
import '../widgets/gig_section_header.dart';
import '../widgets/gig_states.dart';
import '../widgets/poster_artwork.dart';

/// 9. Concert Journal Screen — Read personal live memories or compose/edit
/// an entry with rating, favorite setlist song, mood tags, and notes.
class ConcertJournalScreen extends StatefulWidget {
  const ConcertJournalScreen({super.key, this.initialConcertId});

  /// When provided, opens directly into the memory editor for that concert.
  final String? initialConcertId;

  @override
  State<ConcertJournalScreen> createState() => _ConcertJournalScreenState();
}

class _ConcertJournalScreenState extends State<ConcertJournalScreen> {
  String? _editingConcertId;
  int _rating = 5;
  final Set<String> _selectedMoods = {'Euphoric'};
  final _favTrackController = TextEditingController();
  final _companionsController = TextEditingController();
  final _spotController = TextEditingController();
  final _noteController = TextEditingController();
  final _quoteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _editingConcertId = widget.initialConcertId;
  }

  bool _hydratedInitial = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hydratedInitial && _editingConcertId != null) {
      _hydratedInitial = true;
      _loadConcertIntoEditor(_editingConcertId!);
    }
  }

  @override
  void dispose() {
    _favTrackController.dispose();
    _companionsController.dispose();
    _spotController.dispose();
    _noteController.dispose();
    _quoteController.dispose();
    super.dispose();
  }

  void _loadConcertIntoEditor(String concertId) {
    final state = GigLogScope.read(context);
    final existing = state.journalFor(concertId);
    final concert = state.concertById(concertId);

    setState(() {
      _editingConcertId = concertId;
      if (existing != null) {
        _rating = existing.rating;
        _selectedMoods
          ..clear()
          ..addAll(existing.moodTags);
        _favTrackController.text = existing.favoriteTrack;
        _companionsController.text = existing.companions;
        _spotController.text = existing.spotInVenue;
        _noteController.text = existing.memoryNote;
        _quoteController.text = existing.highlightQuote;
      } else {
        _rating = 5;
        _selectedMoods
          ..clear()
          ..add('Euphoric');
        _favTrackController.text =
            concert != null && concert.setlist.isNotEmpty
                ? concert.setlist.first
                : '';
        _companionsController.text = '';
        _spotController.text = '';
        _noteController.text = '';
        _quoteController.text = '';
      }
    });
  }

  void _saveEntry() {
    if (_editingConcertId == null) return;
    if (_noteController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Write a short memory note before saving.'),
        ),
      );
      return;
    }

    final entry = JournalEntry(
      concertId: _editingConcertId!,
      rating: _rating,
      favoriteTrack: _favTrackController.text.trim().isEmpty
          ? 'Encore Finale'
          : _favTrackController.text.trim(),
      moodTags: _selectedMoods.isEmpty
          ? const ['Electric']
          : _selectedMoods.toList(),
      companions: _companionsController.text.trim().isEmpty
          ? 'Solo night out'
          : _companionsController.text.trim(),
      spotInVenue: _spotController.text.trim().isEmpty
          ? 'Main Floor'
          : _spotController.text.trim(),
      memoryNote: _noteController.text.trim(),
      loggedAtLabel: 'Saved Today',
      highlightQuote: _quoteController.text.trim(),
    );

    GigLogScope.read(context).saveJournalEntry(entry);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Concert memory saved to your Journal.')),
    );
    setState(() {
      _editingConcertId = null;
    });
  }

  void _openConcertPickerSheet() {
    final state = GigLogScope.read(context);
    final concerts = state.allConcerts;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderStrong,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text('Choose a Concert to Log', style: AppTypography.headlineMedium),
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 360),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: concerts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final c = concerts[index];
                      final hasEntry = state.journalFor(c.id) != null;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                          side: const BorderSide(color: AppColors.border),
                        ),
                        tileColor: AppColors.surfaceElevated,
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            width: 44,
                            height: 52,
                            child: PosterArtwork(
                              concert: c,
                              showTypographyOverlay: false,
                            ),
                          ),
                        ),
                        title: Text(c.artist, style: AppTypography.titleMedium),
                        subtitle: Text(
                          '${c.venue} • ${c.dateLabel}',
                          style: AppTypography.bodySmall,
                        ),
                        trailing: Icon(
                          hasEntry
                              ? Icons.edit_outlined
                              : Icons.add_circle_outline_rounded,
                          color: AppColors.violetMuted,
                        ),
                        onTap: () {
                          Navigator.of(ctx).pop();
                          _loadConcertIntoEditor(c.id);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = GigLogScope.of(context);
    final horizontal = AppSpacing.horizontalPadding(context);

    if (_editingConcertId != null) {
      final concert = state.concertById(_editingConcertId!);
      if (concert != null) {
        return _buildEditorScaffold(concert, horizontal);
      }
    }

    final entries = state.journalEntries;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Concert Journal'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: _openConcertPickerSheet,
              icon: const Icon(
                Icons.add_rounded,
                size: 18,
                color: AppColors.violetMuted,
              ),
              label: Text(
                'New Entry',
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.violetMuted,
                ),
              ),
            ),
          ),
        ],
      ),
      body: entries.isEmpty
          ? EmptyStateView(
              icon: Icons.auto_stories_outlined,
              title: 'Your Journal is Quiet',
              subtitle:
                  'Capture setlist highlights, the people beside you, and how the room felt when the lights dropped.',
              actionLabel: 'Write First Memory',
              onAction: _openConcertPickerSheet,
            )
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 32),
              itemCount: entries.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF28144D),
                          AppColors.surfaceElevated,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(color: AppColors.borderStrong),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'MEMORY ARCHIVE',
                                style: AppTypography.labelCaps,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${entries.length} Live Nights Captured',
                                style: AppTypography.headlineMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tap any card to revisit or refine your notes.',
                                style: AppTypography.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.menu_book_rounded,
                          size: 32,
                          color: AppColors.violetMuted,
                        ),
                      ],
                    ),
                  );
                }

                final entry = entries[index - 1];
                final concert = state.concertById(entry.concertId);
                if (concert == null) return const SizedBox.shrink();

                return _JournalMemoryCard(
                  concert: concert,
                  entry: entry,
                  onEdit: () => _loadConcertIntoEditor(concert.id),
                  onDelete: () {
                    state.deleteJournalEntry(concert.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Journal entry deleted.'),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _buildEditorScaffold(Concert concert, double horizontal) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (widget.initialConcertId != null) {
              Navigator.of(context).pop();
            } else {
              setState(() => _editingConcertId = null);
            }
          },
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Log Concert Memory'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Concert header strip
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 60,
                      height: 74,
                      child: PosterArtwork(concert: concert, compact: true),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          concert.dateLabel,
                          style: AppTypography.labelCaps.copyWith(fontSize: 10),
                        ),
                        const SizedBox(height: 4),
                        Text(concert.artist, style: AppTypography.titleLarge),
                        const SizedBox(height: 2),
                        Text(
                          '${concert.venue} • ${concert.city}',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('HOW WAS THE NIGHT?', style: AppTypography.labelCaps),
            const SizedBox(height: 10),
            Row(
              children: List.generate(5, (i) {
                final star = i + 1;
                final active = star <= _rating;
                return IconButton(
                  onPressed: () => setState(() => _rating = star),
                  iconSize: 32,
                  icon: Icon(
                    active ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: active ? AppColors.warning : AppColors.textSubtle,
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),
            Text('ATMOSPHERE TAGS', style: AppTypography.labelCaps),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: MockData.moodCatalog.map((mood) {
                final selected = _selectedMoods.contains(mood);
                return GigFilterChip(
                  label: mood,
                  selected: selected,
                  onTap: () {
                    setState(() {
                      if (selected) {
                        _selectedMoods.remove(mood);
                      } else {
                        _selectedMoods.add(mood);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            GigTextField(
              controller: _favTrackController,
              label: 'Standout Track',
              hint: 'Which song stopped time?',
              prefixIcon: Icons.music_note_rounded,
            ),
            if (concert.setlist.isNotEmpty) ...[
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: concert.setlist.map((song) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        backgroundColor: AppColors.surfaceElevated,
                        side: const BorderSide(color: AppColors.border),
                        label: Text(
                          song,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        onPressed: () {
                          setState(() => _favTrackController.text = song);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: GigTextField(
                    controller: _spotController,
                    label: 'Spot in Venue',
                    hint: 'e.g. Soundboard Rail',
                    prefixIcon: Icons.place_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GigTextField(
                    controller: _companionsController,
                    label: 'Who You Went With',
                    hint: 'e.g. Maya & Leo',
                    prefixIcon: Icons.group_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            GigTextField(
              controller: _quoteController,
              label: 'Stage Quote / Moment (Optional)',
              hint: 'e.g. “Wait for the sky to turn violet.”',
              prefixIcon: Icons.format_quote_rounded,
            ),
            const SizedBox(height: 18),
            GigTextField(
              controller: _noteController,
              label: 'Memory Note',
              hint:
                  'Describe the opening track, crowd energy, lighting, or walk home...',
              maxLines: 5,
            ),
            const SizedBox(height: 28),
            GigPrimaryButton(
              label: 'Save to Journal',
              icon: Icons.bookmark_added_rounded,
              onPressed: _saveEntry,
            ),
          ],
        ),
      ),
    );
  }
}

class _JournalMemoryCard extends StatelessWidget {
  const _JournalMemoryCard({
    required this.concert,
    required this.entry,
    required this.onEdit,
    required this.onDelete,
  });

  final Concert concert;
  final JournalEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceElevated,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 48,
                      height: 58,
                      child: PosterArtwork(
                        concert: concert,
                        showTypographyOverlay: false,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(concert.artist, style: AppTypography.titleLarge),
                        const SizedBox(height: 2),
                        Text(
                          '${concert.venue} • ${concert.dateLabel}',
                          style: AppTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onDelete,
                    tooltip: 'Delete entry',
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 19,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ...List.generate(5, (i) {
                    return Icon(
                      i < entry.rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      size: 16,
                      color: i < entry.rating
                          ? AppColors.warning
                          : AppColors.textSubtle,
                    );
                  }),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Standout: ${entry.favoriteTrack}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.violetSoft,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (entry.highlightQuote.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  entry.highlightQuote,
                  style: AppTypography.titleMedium.copyWith(
                    fontStyle: FontStyle.italic,
                    color: AppColors.violetMuted,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(entry.memoryNote, style: AppTypography.bodyMedium),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ...entry.moodTags.map(
                    (tag) => GigBadge(label: tag),
                  ),
                  GigBadge(
                    label: entry.spotInVenue,
                    accentColor: AppColors.textSecondary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
