import 'package:flutter/material.dart';
import '../models/concert.dart';
import '../services/photo_picker_service.dart';
import '../state/giglog_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/gig_buttons.dart';
import '../widgets/gig_inputs.dart';
import '../widgets/photo_picker_card.dart';
import '../widgets/poster_artwork.dart';

/// Polished post creation screen supporting 1 gallery photo, caption input,
/// optional concert/festival tagging, validation, and multipart upload prep.
class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({
    super.key,
    this.initialConcertId,
    this.previewBuilder,
  });

  final String? initialConcertId;

  /// Optional preview builder forwarded to [PhotoPickerCard] for tests.
  final WidgetBuilder? previewBuilder;

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _captionController = TextEditingController();

  String? _selectedImagePath;
  String? _selectedConcertId;
  bool _isPickingPhoto = false;
  bool _missingImageError = false;
  String? _inlineError;

  @override
  void initState() {
    super.initState();
    _selectedConcertId = widget.initialConcertId;
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    if (_isPickingPhoto) return;
    final state = GigLogScope.read(context);
    state.clearPostError();

    setState(() {
      _isPickingPhoto = true;
      _inlineError = null;
    });

    final result = await state.photoPickerService.pickFromGallery();
    if (!mounted) return;

    setState(() {
      _isPickingPhoto = false;
      switch (result.status) {
        case PhotoPickStatus.picked:
          _selectedImagePath = result.imagePath;
          _missingImageError = false;
        case PhotoPickStatus.cancelled:
          // User backed out of gallery; preserve any existing selection quietly.
          break;
        case PhotoPickStatus.permissionDenied:
        case PhotoPickStatus.error:
          _inlineError = result.errorMessage;
      }
    });
  }

  void _removePhoto() {
    setState(() {
      _selectedImagePath = null;
      _inlineError = null;
    });
  }

  Future<void> _submitPost() async {
    final state = GigLogScope.read(context);
    state.clearPostError();

    final hasImage =
        _selectedImagePath != null && _selectedImagePath!.trim().isNotEmpty;
    final formValid = _formKey.currentState?.validate() ?? false;

    setState(() {
      _missingImageError = !hasImage;
      _inlineError = !hasImage
          ? 'Please select a concert photo from your gallery before posting.'
          : null;
    });

    if (!hasImage || !formValid) return;

    final success = await state.createPost(
      caption: _captionController.text,
      imagePath: _selectedImagePath!,
      concertId: _selectedConcertId,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _inlineError = state.postError ?? 'Upload failed. Please try again.';
      });
    }
  }

  void _openConcertTagSheet(List<Concert> concerts) {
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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Tag Concert or Festival',
                        style: AppTypography.headlineMedium,
                      ),
                    ),
                    if (_selectedConcertId != null)
                      TextButton(
                        onPressed: () {
                          setState(() => _selectedConcertId = null);
                          Navigator.of(ctx).pop();
                        },
                        child: Text(
                          'Clear',
                          style: AppTypography.titleMedium.copyWith(
                            color: AppColors.violetMuted,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 360),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: concerts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final c = concerts[index];
                      final selected = c.id == _selectedConcertId;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                          side: BorderSide(
                            color: selected
                                ? AppColors.violetAccent
                                : AppColors.border,
                          ),
                        ),
                        tileColor: selected
                            ? AppColors.violetTint
                            : AppColors.surfaceElevated,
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
                          selected
                              ? Icons.check_circle_rounded
                              : Icons.add_circle_outline_rounded,
                          color: AppColors.violetMuted,
                        ),
                        onTap: () {
                          setState(() => _selectedConcertId = c.id);
                          Navigator.of(ctx).pop();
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
    final user = state.user;
    final horizontal = AppSpacing.horizontalPadding(context);
    final concerts = state.allConcerts;
    final taggedConcert = _selectedConcertId != null
        ? state.concertById(_selectedConcertId!)
        : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: state.isCreatingPost
              ? null
              : () => Navigator.of(context).pop(false),
          icon: const Icon(Icons.close_rounded),
        ),
        title: const Text('New Post'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(horizontal, 10, horizontal, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Author Profile Header
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryButtonGradient,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.22),
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              user.initials,
                              style: AppTypography.titleLarge,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.name,
                                  style: AppTypography.titleLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${user.handle} • Sharing to Live Feed',
                                  style: AppTypography.bodySmall.copyWith(
                                    color: AppColors.violetSoft,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Error banner (missing photo, permission denied, or upload failure)
                    if (_inlineError != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.12),
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              size: 20,
                              color: AppColors.error,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _inlineError!,
                                style: AppTypography.bodyMedium.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Photo Picker & Preview
                    Text(
                      'CONCERT PHOTO',
                      style: AppTypography.labelCaps.copyWith(
                        fontSize: 10.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    PhotoPickerCard(
                      selectedImagePath: _selectedImagePath,
                      hasError: _missingImageError,
                      isBusy: _isPickingPhoto || state.isCreatingPost,
                      onPickImage: _pickPhoto,
                      onRemoveImage: _removePhoto,
                      customPreviewBuilder: widget.previewBuilder,
                    ),
                    const SizedBox(height: 22),

                    // Caption Field
                    GigTextField(
                      controller: _captionController,
                      label: 'Caption',
                      hint:
                          'How did the crowd react when the lights dropped?',
                      maxLines: 4,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please write a caption for your concert photo';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 22),

                    // Concert / Festival Tagging
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'TAG CONCERT OR FESTIVAL',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelCaps.copyWith(
                              fontSize: 10.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: state.isCreatingPost
                              ? null
                              : () => _openConcertTagSheet(concerts),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            taggedConcert != null ? 'Change' : 'Browse all',
                            style: AppTypography.titleMedium.copyWith(
                              fontSize: 12.5,
                              color: AppColors.violetMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (taggedConcert != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.violetTint,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                          border: Border.all(color: AppColors.violetAccent),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.confirmation_number_outlined,
                              size: 18,
                              color: AppColors.violetMuted,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    taggedConcert.artist,
                                    style: AppTypography.titleMedium,
                                  ),
                                  Text(
                                    '${taggedConcert.venue} • ${taggedConcert.shortDate}',
                                    style: AppTypography.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  setState(() => _selectedConcertId = null),
                              tooltip: 'Remove tag',
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: concerts.take(4).map((concert) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GigFilterChip(
                                label: concert.artist,
                                icon: Icons.music_note_rounded,
                                selected: _selectedConcertId == concert.id,
                                onTap: () => setState(
                                  () => _selectedConcertId = concert.id,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    const SizedBox(height: 28),

                    // Post CTA
                    GigPrimaryButton(
                      label: 'Share Post',
                      icon: Icons.send_rounded,
                      isLoading: state.isCreatingPost,
                      onPressed: _submitPost,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
