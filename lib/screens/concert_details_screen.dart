import 'package:flutter/material.dart';
import '../models/concert.dart';
import '../state/giglog_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/gig_buttons.dart';
import '../widgets/gig_section_header.dart';
import '../widgets/poster_artwork.dart';
import 'concert_journal_screen.dart';

/// 6. Concert Details Screen — Editorial poster hero, venue info, ticket tiers,
/// setlist preview, wishlist toggle, and journal memory action.
class ConcertDetailsScreen extends StatefulWidget {
  const ConcertDetailsScreen({
    super.key,
    required this.concertId,
    this.heroPrefix = 'poster',
  });

  final String concertId;
  final String heroPrefix;

  @override
  State<ConcertDetailsScreen> createState() => _ConcertDetailsScreenState();
}

class _ConcertDetailsScreenState extends State<ConcertDetailsScreen> {
  int _selectedTierIndex = 0;

  @override
  Widget build(BuildContext context) {
    final state = GigLogScope.of(context);
    final concert = state.concertById(widget.concertId);
    if (concert == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(),
        body: const Center(child: Text('Concert not found')),
      );
    }

    final isWishlisted = state.isWishlisted(concert.id);
    final isAttended = state.isAttended(concert.id);
    final journal = state.journalFor(concert.id);
    final horizontal = AppSpacing.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 370,
            pinned: true,
            backgroundColor: AppColors.background,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: AppColors.background.withValues(alpha: 0.7),
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded, size: 20),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: CircleAvatar(
                  backgroundColor: AppColors.background.withValues(alpha: 0.7),
                  child: IconButton(
                    onPressed: () {
                      state.toggleWishlist(concert.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            state.isWishlisted(concert.id)
                                ? 'Saved ${concert.artist} to Wishlist'
                                : 'Removed ${concert.artist} from Wishlist',
                          ),
                        ),
                      );
                    },
                    icon: Icon(
                      isWishlisted
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      color: isWishlisted
                          ? AppColors.violetMuted
                          : AppColors.textPrimary,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: '${widget.heroPrefix}-${concert.id}',
                    child: PosterArtwork(
                      concert: concert,
                      showTypographyOverlay: false,
                    ),
                  ),
                  Positioned(
                    left: horizontal,
                    right: horizontal,
                    bottom: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            GigBadge(
                              label: concert.genre.toUpperCase(),
                              accentColor: concert.posterStyle.accentColor,
                            ),
                            GigBadge(
                              label: isAttended
                                  ? 'ATTENDED'
                                  : concert.ticketStatus.label.toUpperCase(),
                              accentColor: isAttended
                                  ? AppColors.success
                                  : AppColors.violetSoft,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          concert.artist,
                          style: AppTypography.displayLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          concert.tourName,
                          style: AppTypography.titleLarge.copyWith(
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
          SliverPadding(
            padding: EdgeInsets.fromLTRB(horizontal, 20, horizontal, 36),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Quick Schedule & Venue Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _MetaRow(
                        icon: Icons.calendar_today_rounded,
                        label: 'Date',
                        value: concert.dateLabel,
                      ),
                      const Divider(height: 22),
                      _MetaRow(
                        icon: Icons.location_on_outlined,
                        label: 'Venue',
                        value: '${concert.venue} • ${concert.city}',
                      ),
                      const Divider(height: 22),
                      _MetaRow(
                        icon: Icons.schedule_rounded,
                        label: 'Timings',
                        value:
                            'Doors ${concert.doorsTime} • Show ${concert.showTime}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('ABOUT THE NIGHT', style: AppTypography.labelCaps),
                const SizedBox(height: 8),
                Text(concert.description, style: AppTypography.bodyLarge),
                if (concert.supportActs.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  Text('SUPPORT LINEUP', style: AppTypography.labelCaps),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: concert.supportActs
                        .map(
                          (act) => GigBadge(
                            label: act,
                            icon: Icons.music_note_rounded,
                            accentColor: AppColors.textSecondary,
                          ),
                        )
                        .toList(),
                  ),
                ],
                if (concert.ticketTiers.isNotEmpty && !isAttended) ...[
                  const SizedBox(height: 28),
                  const GigSectionHeader(
                    eyebrow: 'Passes',
                    title: 'Ticket Tiers',
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(concert.ticketTiers.length, (index) {
                    final tier = concert.ticketTiers[index];
                    final selected = index == _selectedTierIndex;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _TicketTierCard(
                        tier: tier,
                        selected: selected,
                        onTap: tier.available
                            ? () => setState(() => _selectedTierIndex = index)
                            : null,
                      ),
                    );
                  }),
                ],
                if (concert.setlist.isNotEmpty) ...[
                  const SizedBox(height: 26),
                  GigSectionHeader(
                    eyebrow: isAttended ? 'Played Live' : 'Expected',
                    title: 'Setlist Highlight',
                  ),
                  const SizedBox(height: 12),
                  if (state.setlistSpoilersHidden && !isAttended)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.visibility_off_outlined,
                            color: AppColors.violetMuted,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Setlist spoilers are hidden in your Profile preferences.',
                              style: AppTypography.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusLg),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: List.generate(concert.setlist.length, (i) {
                          final song = concert.setlist[i];
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: i == concert.setlist.length - 1 ? 0 : 12,
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 26,
                                  child: Text(
                                    '${i + 1}'.padLeft(2, '0'),
                                    style: AppTypography.labelCaps.copyWith(
                                      color: AppColors.violetMuted,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    song,
                                    style: AppTypography.titleMedium,
                                  ),
                                ),
                                const Icon(
                                  Icons.graphic_eq_rounded,
                                  size: 16,
                                  color: AppColors.textSubtle,
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),
                ],
                const SizedBox(height: 28),
                // Primary Actions
                if (isAttended) ...[
                  GigPrimaryButton(
                    label: journal != null
                        ? 'Edit Concert Journal'
                        : 'Log Memory in Journal',
                    icon: Icons.edit_note_rounded,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ConcertJournalScreen(
                            initialConcertId: concert.id,
                          ),
                        ),
                      );
                    },
                  ),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        child: GigSecondaryButton(
                          label: isWishlisted ? 'Wishlisted' : 'Wishlist',
                          icon: isWishlisted
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          isActive: isWishlisted,
                          onPressed: () => state.toggleWishlist(concert.id),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GigSecondaryButton(
                          label: 'Mark Attended',
                          icon: Icons.check_circle_outline_rounded,
                          onPressed: () {
                            state.markAttended(concert.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Moved ${concert.artist} to your Concert Archive.',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GigPrimaryButton(
                    label: concert.ticketStatus == TicketStatus.soldOut
                        ? 'Join Waitlist Alert'
                        : 'Reserve Pass • \$${concert.ticketTiers.isNotEmpty ? concert.ticketTiers[_selectedTierIndex].priceUsd : concert.startingPriceUsd}',
                    icon: Icons.confirmation_number_outlined,
                    onPressed: () {
                      if (!isWishlisted) state.toggleWishlist(concert.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            concert.ticketStatus == TicketStatus.soldOut
                                ? 'Added to waitlist & saved to Wishlist.'
                                : 'Pass reserved in demo mode & saved to Wishlist.',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.violetTint,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 18, color: AppColors.violetMuted),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: AppTypography.labelCaps.copyWith(
                  fontSize: 9.5,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(value, style: AppTypography.titleMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _TicketTierCard extends StatelessWidget {
  const _TicketTierCard({
    required this.tier,
    required this.selected,
    required this.onTap,
  });

  final TicketTier tier;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: tier.available ? 1 : 0.45,
      child: Material(
        color: selected ? AppColors.violetTint : AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(
                color: selected ? AppColors.violetAccent : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 20,
                  color: selected ? AppColors.violetMuted : AppColors.textMuted,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tier.name, style: AppTypography.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        '${tier.section} • ${tier.perks}',
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  tier.available ? '\$${tier.priceUsd}' : 'Sold Out',
                  style: AppTypography.titleLarge.copyWith(
                    color: tier.available
                        ? AppColors.violetSoft
                        : AppColors.error,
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
