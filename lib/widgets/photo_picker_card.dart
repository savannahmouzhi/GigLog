import 'dart:io';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Reusable dark editorial photo picker and preview surface for Create Post.
/// Displays an empty gallery-selection prompt or a full-bleed rounded image
/// preview with Replace and Remove controls.
class PhotoPickerCard extends StatelessWidget {
  const PhotoPickerCard({
    super.key,
    required this.selectedImagePath,
    required this.onPickImage,
    required this.onRemoveImage,
    this.hasError = false,
    this.isBusy = false,
    this.customPreviewBuilder,
  });

  final String? selectedImagePath;
  final VoidCallback onPickImage;
  final VoidCallback onRemoveImage;
  final bool hasError;
  final bool isBusy;

  /// Optional builder for tests when a real file doesn't exist on disk.
  final WidgetBuilder? customPreviewBuilder;

  @override
  Widget build(BuildContext context) {
    if (selectedImagePath == null || selectedImagePath!.isEmpty) {
      return Material(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isBusy ? null : onPickImage,
          child: Container(
            height: 230,
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(
                color: hasError ? AppColors.error : AppColors.borderStrong,
                width: hasError ? 1.5 : 1,
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.violetTint.withValues(alpha: 0.45),
                  AppColors.surfaceElevated,
                ],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.violetTint,
                    border: Border.all(color: AppColors.violetAccent),
                  ),
                  child: Icon(
                    isBusy
                        ? Icons.hourglass_top_rounded
                        : Icons.add_photo_alternate_outlined,
                    size: 28,
                    color: AppColors.violetMuted,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isBusy ? 'Opening photo library...' : 'Add Concert Photo',
                  style: AppTypography.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'Select 1 photo from your phone gallery',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      height: 280,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          customPreviewBuilder != null
              ? customPreviewBuilder!(context)
              : _SafeFileImagePreview(path: selectedImagePath!),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 92,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Color(0xD907070A),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: Row(
              children: [
                _OverlayPillButton(
                  icon: Icons.swap_horiz_rounded,
                  label: 'Replace',
                  onTap: isBusy ? null : onPickImage,
                ),
                const SizedBox(width: 8),
                _OverlayPillButton(
                  icon: Icons.delete_outline_rounded,
                  label: 'Remove',
                  isDestructive: true,
                  onTap: isBusy ? null : onRemoveImage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SafeFileImagePreview extends StatelessWidget {
  const _SafeFileImagePreview({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        color: AppColors.surfaceElevated,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.broken_image_outlined,
              size: 36,
              color: AppColors.violetMuted,
            ),
            const SizedBox(height: 8),
            Text(
              'Selected photo preview unavailable',
              style: AppTypography.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _OverlayPillButton extends StatelessWidget {
  const _OverlayPillButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final foreground =
        isDestructive ? AppColors.error : AppColors.textPrimary;
    return Material(
      color: AppColors.background.withValues(alpha: 0.78),
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            border: Border.all(
              color: isDestructive
                  ? AppColors.error.withValues(alpha: 0.45)
                  : Colors.white.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTypography.titleMedium.copyWith(
                  fontSize: 12.5,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
