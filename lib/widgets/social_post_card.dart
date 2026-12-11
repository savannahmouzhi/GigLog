import 'dart:io';
import 'package:flutter/material.dart';
import '../models/concert.dart';
import '../models/social_post.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'poster_artwork.dart';

/// Editorial dark social feed card displaying author header, concert photo,
/// caption, tagged concert badge, post date, and interactive like action.
class SocialPostCard extends StatelessWidget {
  const SocialPostCard({
    super.key,
    required this.post,
    required this.onLikeTap,
    this.taggedConcert,
    this.onTaggedConcertTap,
  });

  final SocialPost post;
  final VoidCallback onLikeTap;
  final Concert? taggedConcert;
  final VoidCallback? onTaggedConcertTap;

  @override
  Widget build(BuildContext context) {
    final artistLabel = post.taggedConcertArtist ?? taggedConcert?.artist;
    final venueLabel = post.taggedConcertVenue ?? taggedConcert?.venue;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                _AuthorAvatar(
                  initials: post.authorInitials,
                  avatarUrl: post.authorAvatarUrl,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMedium,
                      ),
                      const SizedBox(height: 1),
                      Text(
                        '${post.authorHandle} • ${post.formattedDate}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (artistLabel != null)
                  GestureDetector(
                    onTap: onTaggedConcertTap,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 155),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.violetTint,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusPill,
                        ),
                        border: Border.all(
                          color: AppColors.violetAccent.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.confirmation_number_outlined,
                            size: 13,
                            color: AppColors.violetMuted,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              artistLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelCaps.copyWith(
                                fontSize: 9.5,
                                letterSpacing: 0.5,
                                color: AppColors.violetSoft,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Uploaded Photo
          AspectRatio(
            aspectRatio: 4 / 3,
            child: _PostPhotoView(
              post: post,
              taggedConcert: taggedConcert,
            ),
          ),

          // Caption + Tagged Venue + Actions
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.caption,
                  style: AppTypography.bodyLarge.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                if (venueLabel != null) ...[
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: onTaggedConcertTap,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.violetMuted,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            artistLabel != null
                                ? '$artistLabel • $venueLabel'
                                : venueLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.violetSoft,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Material(
                      color: post.isLiked
                          ? AppColors.violetTint
                          : AppColors.surfaceHighlight,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: onLikeTap,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                post.isLiked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 16,
                                color: post.isLiked
                                    ? AppColors.roseAccent
                                    : AppColors.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${post.likesCount}',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      post.formattedDate,
                      style: AppTypography.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthorAvatar extends StatelessWidget {
  const _AuthorAvatar({
    required this.initials,
    this.avatarUrl,
  });

  final String initials;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        gradient: AppColors.primaryButtonGradient,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
        ),
      ),
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      child: avatarUrl != null && avatarUrl!.isNotEmpty
          ? Image.network(
              avatarUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Text(
                initials,
                style: AppTypography.titleMedium.copyWith(fontSize: 13),
              ),
            )
          : Text(
              initials,
              style: AppTypography.titleMedium.copyWith(fontSize: 13),
            ),
    );
  }
}

class _PostPhotoView extends StatelessWidget {
  const _PostPhotoView({
    required this.post,
    this.taggedConcert,
  });

  final SocialPost post;
  final Concert? taggedConcert;

  @override
  Widget build(BuildContext context) {
    switch (post.imageType) {
      case PostImageType.localFile:
        return Image.file(
          File(post.imageSource),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallbackTile(
            icon: Icons.photo_camera_back_outlined,
            label: 'Concert photo attached',
          ),
        );
      case PostImageType.networkUrl:
        return Image.network(
          post.imageSource,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallbackTile(
            icon: Icons.broken_image_outlined,
            label: 'Photo unavailable',
          ),
        );
      case PostImageType.concertShowcase:
        if (taggedConcert != null) {
          return PosterArtwork(
            concert: taggedConcert!,
            showTypographyOverlay: true,
          );
        }
        return _fallbackTile(
          icon: Icons.music_note_rounded,
          label: 'Live moment',
        );
    }
  }

  Widget _fallbackTile({required IconData icon, required String label}) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.purpleDeep,
            AppColors.surfaceElevated,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 34, color: AppColors.violetMuted),
          const SizedBox(height: 8),
          Text(label, style: AppTypography.bodySmall),
        ],
      ),
    );
  }
}
