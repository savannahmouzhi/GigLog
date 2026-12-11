/// Authenticated fan profile displayed in Profile and Home greeting.
class UserProfile {
  const UserProfile({
    required this.name,
    required this.handle,
    required this.email,
    required this.city,
    required this.bio,
    required this.favoriteGenres,
    required this.memberSince,
  });

  final String name;
  final String handle;
  final String email;
  final String city;
  final String bio;
  final List<String> favoriteGenres;
  final String memberSince;

  String get firstName => name.split(' ').first;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'GL';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  UserProfile copyWith({
    String? name,
    String? handle,
    String? email,
    String? city,
    String? bio,
    List<String>? favoriteGenres,
  }) {
    return UserProfile(
      name: name ?? this.name,
      handle: handle ?? this.handle,
      email: email ?? this.email,
      city: city ?? this.city,
      bio: bio ?? this.bio,
      favoriteGenres: favoriteGenres ?? this.favoriteGenres,
      memberSince: memberSince,
    );
  }
}
