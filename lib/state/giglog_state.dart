import 'package:flutter/foundation.dart';
import '../data/mock_concerts.dart';
import '../models/concert.dart';
import '../models/social_post.dart';
import '../models/user_profile.dart';
import '../repositories/post_repository.dart';
import '../services/photo_picker_service.dart';

/// Central reactive store managing authentication, wishlist, archive,
/// concert journals, social feed posts, and UI demo states.
class GigLogState extends ChangeNotifier {
  GigLogState({
    PostRepository? postRepository,
    PhotoPickerService? photoPickerService,
  })  : _postRepository = postRepository ?? LocalMockPostRepository(),
        _photoPickerService = photoPickerService ?? DevicePhotoPickerService() {
    _concerts = List<Concert>.from(MockData.concerts);
    _wishlistIds = {'c1', 'c2', 'c5'};
    _attendedIds = {'p1', 'p2', 'p3', 'p4'};
    _journals = {
      for (final entry in MockData.initialJournals) entry.concertId: entry,
    };
    _posts = List<SocialPost>.from(MockData.initialPosts);
  }

  final PostRepository _postRepository;
  final PhotoPickerService _photoPickerService;

  UserProfile _user = MockData.demoUser;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  bool _isCreatingPost = false;
  String? _postError;
  bool _priceAlertsEnabled = true;
  bool _setlistSpoilersHidden = false;

  late List<Concert> _concerts;
  late Set<String> _wishlistIds;
  late Set<String> _attendedIds;
  late Map<String, JournalEntry> _journals;
  late List<SocialPost> _posts;

  UserProfile get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  bool get isCreatingPost => _isCreatingPost;
  String? get postError => _postError;
  bool get priceAlertsEnabled => _priceAlertsEnabled;
  bool get setlistSpoilersHidden => _setlistSpoilersHidden;
  PhotoPickerService get photoPickerService => _photoPickerService;

  List<Concert> get allConcerts => List.unmodifiable(_concerts);
  List<SocialPost> get posts => List.unmodifiable(_posts);

  List<Concert> get featuredConcerts =>
      _concerts.where((c) => c.isFeatured && !c.isPast).toList();

  List<Concert> get upcomingConcerts =>
      _concerts.where((c) => !c.isPast).toList();

  List<Concert> get wishlistConcerts =>
      _concerts.where((c) => _wishlistIds.contains(c.id)).toList();

  List<Concert> get archivedConcerts =>
      _concerts.where((c) => _attendedIds.contains(c.id)).toList()
        ..sort((a, b) => b.year.compareTo(a.year));

  List<JournalEntry> get journalEntries => _journals.values.toList();

  bool isWishlisted(String concertId) => _wishlistIds.contains(concertId);
  bool isAttended(String concertId) => _attendedIds.contains(concertId);
  JournalEntry? journalFor(String concertId) => _journals[concertId];

  Concert? concertById(String id) {
    for (final c in _concerts) {
      if (c.id == id) return c;
    }
    return null;
  }

  int get uniqueVenueCount =>
      archivedConcerts.map((c) => c.venue).toSet().length;

  int get uniqueCityCount =>
      archivedConcerts.map((c) => c.city).toSet().length;

  /// Computes genre breakdown across attended + wishlisted shows for Profile.
  Map<String, int> get genreBreakdown {
    final counts = <String, int>{};
    for (final c in [...archivedConcerts, ...wishlistConcerts]) {
      counts[c.genre] = (counts[c.genre] ?? 0) + 1;
    }
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map<String, int>.fromEntries(entries);
  }

  void clearPostError() {
    if (_postError != null) {
      _postError = null;
      notifyListeners();
    }
  }

  /// Uploads a new concert photo post through [PostRepository] and prepends it
  /// to the top of the social feed on success.
  Future<bool> createPost({
    required String caption,
    required String imagePath,
    String? concertId,
  }) async {
    _isCreatingPost = true;
    _postError = null;
    notifyListeners();

    try {
      final taggedConcert = concertId != null ? concertById(concertId) : null;
      final created = await _postRepository.createPost(
        payload: CreatePostPayload(
          caption: caption,
          imagePath: imagePath,
          concertId: concertId,
        ),
        author: _user,
        taggedConcert: taggedConcert,
      );
      _posts.insert(0, created);
      _isCreatingPost = false;
      notifyListeners();
      return true;
    } on PostUploadException catch (e) {
      _postError = e.message;
      _isCreatingPost = false;
      notifyListeners();
      return false;
    } catch (_) {
      _postError = 'Unexpected error while publishing your post.';
      _isCreatingPost = false;
      notifyListeners();
      return false;
    }
  }

  void togglePostLike(String postId) {
    final idx = _posts.indexWhere((p) => p.id == postId);
    if (idx == -1) return;
    final current = _posts[idx];
    final nextLiked = !current.isLiked;
    _posts[idx] = current.copyWith(
      isLiked: nextLiked,
      likesCount: current.likesCount + (nextLiked ? 1 : -1),
    );
    notifyListeners();
  }

  void signIn({String? email}) {
    if (email != null && email.trim().isNotEmpty) {
      final cleanEmail = email.trim();
      final nameGuess = cleanEmail.split('@').first.replaceAll('.', ' ');
      final formatted = nameGuess
          .split(' ')
          .where((p) => p.isNotEmpty)
          .map((p) => p[0].toUpperCase() + p.substring(1))
          .join(' ');
      if (formatted.isNotEmpty && cleanEmail != MockData.demoUser.email) {
        _user = _user.copyWith(
          name: formatted,
          email: cleanEmail,
          handle: '@${cleanEmail.split('@').first.toLowerCase()}',
        );
      }
    }
    _isAuthenticated = true;
    notifyListeners();
  }

  void register({
    required String name,
    required String handle,
    required String email,
    required List<String> genres,
  }) {
    final cleanHandle = handle.startsWith('@') ? handle : '@$handle';
    _user = UserProfile(
      name: name.trim(),
      handle: cleanHandle.trim(),
      email: email.trim(),
      city: 'New York, NY',
      bio: 'Live music collector • Tracking upcoming sets and venue memories.',
      favoriteGenres: genres.isEmpty ? ['Indie', 'Electronic'] : genres,
      memberSince: '2026',
    );
    _isAuthenticated = true;
    notifyListeners();
  }

  void signOut() {
    _isAuthenticated = false;
    notifyListeners();
  }

  void toggleWishlist(String concertId) {
    if (_wishlistIds.contains(concertId)) {
      _wishlistIds.remove(concertId);
    } else {
      _wishlistIds.add(concertId);
    }
    notifyListeners();
  }

  void clearWishlist() {
    _wishlistIds.clear();
    notifyListeners();
  }

  void markAttended(String concertId) {
    _attendedIds.add(concertId);
    _wishlistIds.remove(concertId);
    notifyListeners();
  }

  void removeFromArchive(String concertId) {
    _attendedIds.remove(concertId);
    notifyListeners();
  }

  void saveJournalEntry(JournalEntry entry) {
    _attendedIds.add(entry.concertId);
    _wishlistIds.remove(entry.concertId);
    _journals[entry.concertId] = entry;
    notifyListeners();
  }

  void deleteJournalEntry(String concertId) {
    _journals.remove(concertId);
    notifyListeners();
  }

  void togglePriceAlerts(bool value) {
    _priceAlertsEnabled = value;
    notifyListeners();
  }

  void toggleSetlistSpoilers(bool value) {
    _setlistSpoilersHidden = value;
    notifyListeners();
  }

  /// Simulates a short asynchronous data refresh to demonstrate skeleton states.
  Future<void> triggerLoadingPreview({
    Duration duration = const Duration(milliseconds: 1100),
  }) async {
    _isLoading = true;
    notifyListeners();
    await Future<void>.delayed(duration);
    _isLoading = false;
    notifyListeners();
  }
}
