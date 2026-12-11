import 'package:flutter/material.dart';
import '../models/concert.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'poster_artwork.dart';

/// Portrait editorial concert poster card used in Home carousels & Discover grid.
class ConcertPosterCard extends StatelessWidget {
  const ConcertPosterCard({
    super.key,
    required this.concert,
    required this.isWishlisted,
    required this.onTap,
    required this.onWishlistTap,
    this.width = 186,
    this.heroPrefix = 'poster',
  });

  final Concert concert;
  final bool isWishlisted;
  final VoidCallback onTap;
  final VoidCallback onWishlistTap;
  final double? width;
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Material(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: '$heroPrefix-${concert.id}',
                        child: PosterArtwork(concert: concert),
                      ),
                      Positioned(
                        left: 10,
                        top: 10,
                        child: _DatePill(label: concert.shortDate),
                      ),
                      Positioned(
                        right: 8,
                        top: 8,
                        child: _WishlistIconButton(
                          isWishlisted: isWishlisted,
                          onTap: onWishlistTap,
                        ),
                      ),
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 10,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              concert.tourName.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelCaps.copyWith(
                                fontSize: 9.5,
                                color: concert.posterStyle.accentColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              concert.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.headlineMedium.copyWith(
                                fontSize: 17,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              concert.venue,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              concert.city,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '\$${concert.startingPriceUsd}',
                        style: AppTypography.titleMedium.copyWith(
                          color: AppColors.violetMuted,
                        ),
                      ),
                    ],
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

/// Wide featured spotlight card for Home hero carousel.
class FeaturedSpotlightCard extends StatelessWidget {
  const FeaturedSpotlightCard({
    super.key,
    required this.concert,
    required this.isWishlisted,
    required this.onTap,
    required this.onWishlistTap,
  });

  final Concert concert;
  final bool isWishlisted;
  final VoidCallback onTap;
  final VoidCallback onWishlistTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceElevated,
      borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(
                tag: 'featured-${concert.id}',
                child: PosterArtwork(
                  concert: concert,
                  showTypographyOverlay: false,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _StatusChip(status: concert.ticketStatus),
                        _WishlistIconButton(
                          isWishlisted: isWishlisted,
                          onTap: onWishlistTap,
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      '${concert.genre.toUpperCase()} • ${concert.shortDate}',
                      style: AppTypography.labelCaps.copyWith(
                        color: concert.posterStyle.accentColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      concert.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.displayMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${concert.tourName} — ${concert.venue}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryButtonGradient,
                            borderRadius: BorderRadius.circular(
                              AppSpacing.radiusPill,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'View Show',
                                style: AppTypography.titleMedium.copyWith(
                                  fontSize: 12.5,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 15,
                                color: AppColors.textPrimary,
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'From \$${concert.startingPriceUsd}',
                          style: AppTypography.titleMedium.copyWith(
                            color: AppColors.violetSoft,
                          ),
                        ),
                      ],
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

/// Horizontal editorial ticket-stub row card for Wishlist, Discover list, and Archive.
class ConcertRowCard extends StatelessWidget {
  const ConcertRowCard({
    super.key,
    required this.concert,
    required this.onTap,
    this.trailing,
    this.subtitleBadge,
    this.heroPrefix = 'row',
  });

  final Concert concert;
  final VoidCallback onTap;
  final Widget? trailing;
  final Widget? subtitleBadge;
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceElevated,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Hero(
                tag: '$heroPrefix-${concert.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  child: SizedBox(
                    width: 72,
                    height: 90,
                    child: PosterArtwork(
                      concert: concert,
                      compact: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      concert.dateLabel,
                      style: AppTypography.labelCaps.copyWith(
                        fontSize: 10,
                        color: concert.posterStyle.accentColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      concert.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${concert.venue} • ${concert.city}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall,
                    ),
                    if (subtitleBadge != null) ...[
                      const SizedBox(height: 8),
                      subtitleBadge!,
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DatePill extends StatelessWidget {
  const _DatePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Text(
        label,
        style: AppTypography.labelCaps.copyWith(
          fontSize: 9.5,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _WishlistIconButton extends StatelessWidget {
  const _WishlistIconButton({
    required this.isWishlisted,
    required this.onTap,
  });

  final bool isWishlisted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: AppColors.background.withValues(alpha: 0.65),
          shape: BoxShape.circle,
          border: Border.all(
            color: isWishlisted
                ? AppColors.violetAccent
                : Colors.white.withValues(alpha: 0.16),
          ),
        ),
        child: Icon(
          isWishlisted ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          size: 18,
          color: isWishlisted ? AppColors.violetMuted : AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final TicketStatus status;

  @override
  Widget build(BuildContext context) {
    final Color dotColor;
    switch (status) {
      case TicketStatus.onSale:
        dotColor = AppColors.success;
      case TicketStatus.lowTickets:
        dotColor = AppColors.warning;
      case TicketStatus.presale:
        dotColor = AppColors.violetMuted;
      case TicketStatus.soldOut:
        dotColor = AppColors.error;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.74),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status.label.toUpperCase(),
            style: AppTypography.labelCaps.copyWith(
              fontSize: 9.5,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
