/// Source type for rendering a post's image cleanly across seeded mock items,
/// newly picked local gallery files, and future Laravel CDN/storage URLs.
enum PostImageType {
  localFile,
  networkUrl,
  concertShowcase,
}

/// Payload submitted when creating a new post.
/// Mirrors the Laravel `POST /api/posts` multipart fields.
class CreatePostPayload {
  const CreatePostPayload({
    required this.caption,
    required this.imagePath,
    this.concertId,
  });

  final String caption;
  final String imagePath;
  final String? concertId;
}

/// Social feed post sharing a concert photo, caption, and optional tagged show.
class SocialPost {
  const SocialPost({
    required this.id,
    required this.authorName,
    required this.authorHandle,
    required this.authorInitials,
    required this.caption,
    required this.imageSource,
    required this.imageType,
    required this.createdAt,
    this.authorAvatarUrl,
    this.concertId,
    this.taggedConcertArtist,
    this.taggedConcertVenue,
    this.likesCount = 0,
    this.isLiked = false,
  });

  final String id;
  final String authorName;
  final String authorHandle;
  final String authorInitials;
  final String? authorAvatarUrl;
  final String caption;
  final String imageSource;
  final PostImageType imageType;
  final DateTime createdAt;
  final String? concertId;
  final String? taggedConcertArtist;
  final String? taggedConcertVenue;
  final int likesCount;
  final bool isLiked;

  /// Parses a post returned from the Laravel REST API (`POST /api/posts` or `GET /api/posts`).
  factory SocialPost.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>?;
    final concert = json['concert'] as Map<String, dynamic>?;
    final name = (user?['name'] ?? json['author_name'] ?? 'GigLog Listener')
        .toString();
    final handle = (user?['handle'] ?? json['author_handle'] ?? '@listener')
        .toString();
    final parts = name.trim().split(RegExp(r'\s+'));
    final initials = parts.length > 1
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : (name.isNotEmpty ? name[0].toUpperCase() : 'GL');

    return SocialPost(
      id: (json['id'] ?? '').toString(),
      authorName: name,
      authorHandle: handle.startsWith('@') ? handle : '@$handle',
      authorInitials: initials,
      authorAvatarUrl: user?['avatar_url'] as String?,
      caption: (json['caption'] ?? '').toString(),
      imageSource: (json['image_url'] ?? json['image'] ?? '').toString(),
      imageType: PostImageType.networkUrl,
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ??
          DateTime.now(),
      concertId: (json['concert_id'] ?? concert?['id'])?.toString(),
      taggedConcertArtist: concert?['artist']?.toString(),
      taggedConcertVenue: concert?['venue']?.toString(),
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
      isLiked: (json['is_liked'] as bool?) ?? false,
    );
  }

  SocialPost copyWith({
    int? likesCount,
    bool? isLiked,
  }) {
    return SocialPost(
      id: id,
      authorName: authorName,
      authorHandle: authorHandle,
      authorInitials: authorInitials,
      authorAvatarUrl: authorAvatarUrl,
      caption: caption,
      imageSource: imageSource,
      imageType: imageType,
      createdAt: createdAt,
      concertId: concertId,
      taggedConcertArtist: taggedConcertArtist,
      taggedConcertVenue: taggedConcertVenue,
      likesCount: likesCount ?? this.likesCount,
      isLiked: isLiked ?? this.isLiked,
    );
  }

  /// Concise human-readable timestamp for feed cards.
  String get formattedDate {
    final now = DateTime.now();
    final diff = now.difference(createdAt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[createdAt.month - 1]} ${createdAt.day}, ${createdAt.year}';
  }
}
