import 'package:flutter/material.dart';
import '../data/mock_concerts.dart';
import '../models/concert.dart';
import '../state/giglog_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/concert_poster_card.dart';
import '../widgets/gig_buttons.dart';
import '../widgets/gig_inputs.dart';
import '../widgets/gig_section_header.dart';
import '../widgets/gig_states.dart';
import 'concert_details_screen.dart';

/// 5. Discover Screen — Searchable concert catalog with genre filters,
/// responsive poster grid vs editorial list toggle, and loading/empty states.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedGenre = 'All';
  bool _isGridView = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Concert> _filter(List<Concert> source) {
    final query = _searchController.text.trim().toLowerCase();
    return source.where((c) {
      final matchesGenre =
          _selectedGenre == 'All' || c.genre == _selectedGenre;
      final matchesQuery = query.isEmpty ||
          c.artist.toLowerCase().contains(query) ||
          c.venue.toLowerCase().contains(query) ||
          c.city.toLowerCase().contains(query) ||
          c.tourName.toLowerCase().contains(query);
      return matchesGenre && matchesQuery;
    }).toList();
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedGenre = 'All';
    });
  }

  void _openDetails(Concert concert, String prefix) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConcertDetailsScreen(
          concertId: concert.id,
          heroPrefix: prefix,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = GigLogScope.of(context);
    final horizontal = AppSpacing.horizontalPadding(context);
    final columns = AppSpacing.gridColumns(context);
    final filtered = _filter(state.upcomingConcerts);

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
                        Text('CATALOG', style: AppTypography.labelCaps),
                        const SizedBox(height: 4),
                        Text('Discover Shows', style: AppTypography.displayMedium),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _isGridView = !_isGridView),
                    tooltip:
                        _isGridView ? 'Switch to list view' : 'Switch to grid view',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.surfaceElevated,
                      side: const BorderSide(color: AppColors.border),
                    ),
                    icon: Icon(
                      _isGridView
                          ? Icons.view_agenda_outlined
                          : Icons.grid_view_rounded,
                      size: 20,
                      color: AppColors.violetMuted,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontal),
              child: GigSearchField(
                controller: _searchController,
                hint: 'Search artists, venues, or cities...',
                onChanged: (_) => setState(() {}),
                onClear: () => setState(() => _searchController.clear()),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                itemCount: MockData.allGenres.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final genre = MockData.allGenres[index];
                  return GigFilterChip(
                    label: genre,
                    selected: _selectedGenre == genre,
                    onTap: () => setState(() => _selectedGenre = genre),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: state.isLoading
                  ? SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: horizontal),
                      child: const ConcertFeedSkeleton(showSpotlight: false),
                    )
                  : filtered.isEmpty
                      ? EmptyStateView(
                          icon: Icons.search_off_rounded,
                          title: 'No Matching Shows',
                          subtitle:
                              'Try another artist name, venue, or clear your active genre filter.',
                          actionLabel: 'Reset Filters',
                          onAction: _resetFilters,
                        )
                      : RefreshIndicator(
                          color: AppColors.violetAccent,
                          backgroundColor: AppColors.surfaceElevated,
                          onRefresh: () => state.triggerLoadingPreview(),
                          child: _isGridView
                              ? GridView.builder(
                                  padding: EdgeInsets.fromLTRB(
                                    horizontal,
                                    4,
                                    horizontal,
                                    AppSpacing.bottomNavClearance,
                                  ),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    mainAxisSpacing: 14,
                                    crossAxisSpacing: 14,
                                    childAspectRatio: 0.66,
                                  ),
                                  itemCount: filtered.length,
                                  itemBuilder: (context, index) {
                                    final concert = filtered[index];
                                    return ConcertPosterCard(
                                      concert: concert,
                                      width: null,
                                      heroPrefix: 'discover-grid',
                                      isWishlisted:
                                          state.isWishlisted(concert.id),
                                      onTap: () => _openDetails(
                                        concert,
                                        'discover-grid',
                                      ),
                                      onWishlistTap: () =>
                                          state.toggleWishlist(concert.id),
                                    );
                                  },
                                )
                              : ListView.separated(
                                  padding: EdgeInsets.fromLTRB(
                                    horizontal,
                                    4,
                                    horizontal,
                                    AppSpacing.bottomNavClearance,
                                  ),
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final concert = filtered[index];
                                    final wishlisted =
                                        state.isWishlisted(concert.id);
                                    return ConcertRowCard(
                                      concert: concert,
                                      heroPrefix: 'discover-list',
                                      onTap: () => _openDetails(
                                        concert,
                                        'discover-list',
                                      ),
                                      subtitleBadge: Wrap(
                                        spacing: 8,
                                        runSpacing: 4,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          GigBadge(label: concert.genre),
                                          Text(
                                            'From \$${concert.startingPriceUsd}',
                                            style: AppTypography.bodySmall
                                                .copyWith(
                                              color: AppColors.violetSoft,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      trailing: IconButton(
                                        onPressed: () =>
                                            state.toggleWishlist(concert.id),
                                        icon: Icon(
                                          wishlisted
                                              ? Icons.bookmark_rounded
                                              : Icons.bookmark_border_rounded,
                                          color: wishlisted
                                              ? AppColors.violetMuted
                                              : AppColors.textMuted,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
