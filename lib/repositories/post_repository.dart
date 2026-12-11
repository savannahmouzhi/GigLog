import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/concert.dart';
import '../models/social_post.dart';
import '../models/user_profile.dart';

/// Thrown when uploading a post or fetching the feed fails.
class PostUploadException implements Exception {
  const PostUploadException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Contract for creating and loading social concert posts.
abstract class PostRepository {
  Future<SocialPost> createPost({
    required CreatePostPayload payload,
    required UserProfile author,
    Concert? taggedConcert,
  });
}

/// Production-ready Laravel REST API repository using `multipart/form-data`.
///
/// Expected endpoint:
/// `POST {baseUrl}/api/posts`
/// Fields: `caption`, `concert_id` (optional), `image` (file)
class LaravelPostRepository implements PostRepository {
  LaravelPostRepository({
    required this.baseUrl,
    this.authTokenProvider,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final Future<String?> Function()? authTokenProvider;
  final http.Client _client;

  @override
  Future<SocialPost> createPost({
    required CreatePostPayload payload,
    required UserProfile author,
    Concert? taggedConcert,
  }) async {
    final normalizedBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final uri = Uri.parse('$normalizedBase/api/posts');

    final request = http.MultipartRequest('POST', uri)
      ..headers['Accept'] = 'application/json'
      ..fields['caption'] = payload.caption.trim();

    if (payload.concertId != null && payload.concertId!.isNotEmpty) {
      request.fields['concert_id'] = payload.concertId!;
    }

    if (authTokenProvider != null) {
      final token = await authTokenProvider!();
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
    }

    final file = File(payload.imagePath);
    if (!await file.exists()) {
      throw const PostUploadException(
        'Selected image file could not be read from device storage.',
      );
    }

    request.files.add(
      await http.MultipartFile.fromPath('image', payload.imagePath),
    );

    try {
      final streamedResponse = await _client.send(request);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        final data = decoded is Map<String, dynamic>
            ? (decoded['data'] is Map<String, dynamic>
                ? decoded['data'] as Map<String, dynamic>
                : decoded)
            : throw const PostUploadException(
                'Unexpected response format from server.',
              );
        return SocialPost.fromJson(data);
      }

      String serverMessage =
          'Upload failed with status ${response.statusCode}.';
      try {
        final errBody = jsonDecode(response.body);
        if (errBody is Map<String, dynamic> && errBody['message'] != null) {
          serverMessage = errBody['message'].toString();
        }
      } catch (_) {
        // Keep HTTP status fallback message if response is non-JSON.
      }

      throw PostUploadException(
        serverMessage,
        statusCode: response.statusCode,
      );
    } on PostUploadException {
      rethrow;
    } on SocketException {
      throw const PostUploadException(
        'Could not reach the GigLog server. Check your internet connection.',
      );
    } catch (e) {
      throw PostUploadException('Failed to upload post: $e');
    }
  }
}

/// Temporary local repository used while the Laravel API is under development.
/// Validates the payload and stores the local gallery file path in-memory
/// without pretending a remote backend responded.
class LocalMockPostRepository implements PostRepository {
  LocalMockPostRepository({
    this.simulatedDelay = const Duration(milliseconds: 650),
    this.shouldSimulateFailure = false,
  });

  final Duration simulatedDelay;
  bool shouldSimulateFailure;

  @override
  Future<SocialPost> createPost({
    required CreatePostPayload payload,
    required UserProfile author,
    Concert? taggedConcert,
  }) async {
    await Future<void>.delayed(simulatedDelay);

    if (shouldSimulateFailure) {
      throw const PostUploadException(
        'Could not upload photo right now. Please try again.',
      );
    }

    if (payload.caption.trim().isEmpty) {
      throw const PostUploadException('Caption cannot be empty.');
    }

    if (payload.imagePath.trim().isEmpty) {
      throw const PostUploadException('Please select a concert photo.');
    }

    return SocialPost(
      id: 'local_${DateTime.now().microsecondsSinceEpoch}',
      authorName: author.name,
      authorHandle: author.handle,
      authorInitials: author.initials,
      caption: payload.caption.trim(),
      imageSource: payload.imagePath,
      imageType: PostImageType.localFile,
      createdAt: DateTime.now(),
      concertId: taggedConcert?.id ?? payload.concertId,
      taggedConcertArtist: taggedConcert?.artist,
      taggedConcertVenue: taggedConcert?.venue,
      likesCount: 0,
      isLiked: false,
    );
  }
}
