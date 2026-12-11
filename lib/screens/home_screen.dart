import 'package:flutter/material.dart';
import '../models/concert.dart';
import '../state/giglog_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/concert_poster_card.dart';
import '../widgets/gig_section_header.dart';
import '../widgets/gig_states.dart';
import '../widgets/social_post_card.dart';
import 'concert_details_screen.dart';
import 'concert_journal_screen.dart';
import 'create_post_screen.dart';

/// 4. Home Screen — Curated concert spotlight, personalized upcoming deck,
/// countdown banner, and recent live memories.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onNavigateTab,
  });

  final ValueChanged<int> onNavigateTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _spotlightController = PageController(
    viewportFraction: 0.9,
  );
  int _spotlightIndex = 0;

  @override
  void dispose() {
    _spotlightController.dispose();
    super.dispose();
  }

  void _openDetails(Concert concert, {String heroPrefix = 'home'}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConcertDetailsScreen(
          concertId: concert.id,
          heroPrefix: heroPrefix,
        ),
      ),
    );
  }

  Future<void> _openCreatePost() async {
    final posted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const CreatePostScreen(),
      ),
    );
    if (posted == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your concert moment is live on the feed!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = GigLogScope.of(context);
    final horizontal = AppSpacing.horizontalPadding(context);
    final featured = state.featuredConcerts;
    final upcoming = state.upcomingConcerts;
    final wishlist = state.wishlistConcerts;
    final nextShow = wishlist.isNotEmpty ? wishlist.first : null;
    final journals = state.journalEntries;
    final posts = state.posts;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 280,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppColors.heroAmbientGradient,
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: RefreshIndicator(
              color: AppColors.violetAccent,
              backgroundColor: AppColors.surfaceElevated,
              onRefresh: () => state.triggerLoadingPreview(),
              child: ListView(
                padding: const EdgeInsets.only(
                  top: 16,
                  bottom: AppSpacing.bottomNavClearance,
                ),
                children: [
                  // Header
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontal),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TONIGHT IN ${state.user.city.toUpperCase()}',
                                style: AppTypography.labelCaps,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Hey, ${state.user.firstName}',
                                style: AppTypography.displayMedium,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: _openCreatePost,
                          tooltip: 'Create Post',
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.violetTint,
                            side: const BorderSide(
                              color: AppColors.violetAccent,
                            ),
                          ),
                          icon: const Icon(
                            Icons.add_a_photo_outlined,
                            size: 20,
                            color: AppColors.violetSoft,
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () => state.triggerLoadingPreview(),
                          tooltip: 'Refresh feed',
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.surfaceElevated,
                            side: const BorderSide(color: AppColors.border),
                          ),
                          icon: const Icon(
                            Icons.refresh_rounded,
                            size: 20,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const ConcertJournalScreen(),
                              ),
                            );
                          },
                          tooltip: 'Open Concert Journal',
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.violetTint,
                            side: const BorderSide(
                              color: AppColors.borderStrong,
                            ),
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
                  const SizedBox(height: 22),

                  if (state.isLoading)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: horizontal),
                      child: const ConcertFeedSkeleton(),
                    )
                  else ...[
                    // Next Wishlisted Show Countdown Pill
                    if (nextShow != null) ...[
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: horizontal),
                        child: _NextShowBanner(
                          concert: nextShow,
                          onTap: () => _openDetails(
                            nextShow,
                            heroPrefix: 'next-banner',
                          ),
                        ),
                      ),
                      const SizedBox(height: 26),
                    ],

                    // Live Community Social Feed
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: horizontal),
                      child: GigSectionHeader(
                        eyebrow: 'Community',
                        title: 'Live Crowd Feed',
                        actionLabel: 'Share Photo',
                        onAction: _openCreatePost,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: horizontal),
                      child: Column(
                        children: [
                          _CreatePostPromptCard(
                            userInitials: state.user.initials,
                            userName: state.user.firstName,
                            onTap: _openCreatePost,
                          ),
                          const SizedBox(height: 14),
                          ...posts.map((post) {
                            final taggedConcert = post.concertId != null
                                ? state.concertById(post.concertId!)
                                : null;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: SocialPostCard(
                                post: post,
                                taggedConcert: taggedConcert,
                                onLikeTap: () => state.togglePostLike(post.id),
                                onTaggedConcertTap: taggedConcert != null
                                    ? () => _openDetails(
                                          taggedConcert,
                                          heroPrefix: 'feed-${post.id}',
                                        )
                                    : null,
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Spotlight Carousel
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: horizontal),
                      child: GigSectionHeader(
                        eyebrow: 'Editorial Picks',
                        title: 'Spotlight Shows',
                        actionLabel: 'Explore',
                        onAction: () => widget.onNavigateTab(1),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 256,
                      child: PageView.builder(
                        controller: _spotlightController,
                        itemCount: featured.length,
                        onPageChanged: (index) =>
                            setState(() => _spotlightIndex = index),
                        itemBuilder: (context, index) {
                          final concert = featured[index];
                          return Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: FeaturedSpotlightCard(
                              concert: concert,
                              isWishlisted: state.isWishlisted(concert.id),
                              onTap: () => _openDetails(
                                concert,
                                heroPrefix: 'featured',
                              ),
                              onWishlistTap: () =>
                                  state.toggleWishlist(concert.id),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(featured.length, (i) {
                        final active = i == _spotlightIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: active ? 22 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.violetAccent
                                : AppColors.borderStrong,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 28),

                    // Curated Poster Deck
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: horizontal),
                      child: GigSectionHeader(
                        eyebrow: 'On Your Radar',
                        title: 'Upcoming Poster Drops',
                        actionLabel: 'See all',
                        onAction: () => widget.onNavigateTab(1),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 268,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: horizontal),
                        itemCount: upcoming.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final concert = upcoming[index];
                          return ConcertPosterCard(
                            concert: concert,
                            heroPrefix: 'home-deck',
                            isWishlisted: state.isWishlisted(concert.id),
                            onTap: () => _openDetails(
                              concert,
                              heroPrefix: 'home-deck',
                            ),
                            onWishlistTap: () =>
                                state.toggleWishlist(concert.id),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Recent Memories
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: horizontal),
                      child: GigSectionHeader(
                        eyebrow: 'From Your Journal',
                        title: 'Recent Live Memories',
                        actionLabel: 'Open Journal',
                        onAction: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ConcertJournalScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: horizontal),
                      child: journals.isEmpty
                          ? Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceElevated,
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.radiusLg),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.edit_note_rounded,
                                    color: AppColors.violetMuted,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'No memories logged yet. Tap any past gig to write your first note.',
                                      style: AppTypography.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              children: journals.take(2).map((entry) {
                                final concert =
                                    state.concertById(entry.concertId);
                                if (concert == null) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: ConcertRowCard(
                                    concert: concert,
                                    heroPrefix: 'home-mem',
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => ConcertJournalScreen(
                                            initialConcertId: concert.id,
                                          ),
                                        ),
                                      );
                                    },
                                    subtitleBadge: Row(
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 14,
                                          color: AppColors.warning,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            '${entry.rating}.0 • "${entry.favoriteTrack}"',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style:
                                                AppTypography.bodySmall.copyWith(
                                              color: AppColors.violetSoft,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    trailing: const Icon(
                                      Icons.chevron_right_rounded,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                );
                              }).toList(),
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
  }
}

class _NextShowBanner extends StatelessWidget {
  const _NextShowBanner({
    required this.concert,
    required this.onTap,
  });

  final Concert concert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final days = concert.daysUntil ?? 14;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF2B1354),
                AppColors.surfaceElevated,
              ],
            ),
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.background.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.violetAccent),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$days',
                      style: AppTypography.numericStat.copyWith(fontSize: 18),
                    ),
                    Text(
                      'DAYS',
                      style: AppTypography.labelCaps.copyWith(fontSize: 8.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NEXT ON YOUR WISHLIST',
                      style: AppTypography.labelCaps.copyWith(fontSize: 9.5),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      concert.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleLarge,
                    ),
                    Text(
                      '${concert.venue} • ${concert.dateLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: AppColors.violetMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreatePostPromptCard extends StatelessWidget {
  const _CreatePostPromptCard({
    required this.userInitials,
    required this.userName,
    required this.onTap,
  });

  final String userInitials;
  final String userName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceElevated,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryButtonGradient,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  userInitials,
                  style: AppTypography.titleMedium.copyWith(fontSize: 12),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Share a photo from last night, $userName...',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.violetTint,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  border: Border.all(
                    color: AppColors.violetAccent.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.photo_library_outlined,
                      size: 14,
                      color: AppColors.violetMuted,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Post',
                      style: AppTypography.titleMedium.copyWith(
                        fontSize: 12,
                        color: AppColors.violetSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
