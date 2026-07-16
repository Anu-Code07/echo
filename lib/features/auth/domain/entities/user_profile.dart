import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    this.displayName = '',
    this.bio = '',
    this.avatarUrl,
    this.memoryCount = 0,
    this.citiesVisited = 0,
    this.countriesVisited = 0,
  });

  final String id;
  final String displayName;
  final String bio;
  final String? avatarUrl;
  final int memoryCount;
  final int citiesVisited;
  final int countriesVisited;

  UserProfile copyWith({
    String? displayName,
    String? bio,
    String? avatarUrl,
    bool clearAvatarUrl = false,
    int? memoryCount,
    int? citiesVisited,
    int? countriesVisited,
  }) {
    return UserProfile(
      id: id,
      displayName: displayName ?? this.displayName,
      bio: bio ?? this.bio,
      avatarUrl: clearAvatarUrl ? null : (avatarUrl ?? this.avatarUrl),
      memoryCount: memoryCount ?? this.memoryCount,
      citiesVisited: citiesVisited ?? this.citiesVisited,
      countriesVisited: countriesVisited ?? this.countriesVisited,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      displayName: (json['display_name'] as String?) ?? '',
      bio: (json['bio'] as String?) ?? '',
      avatarUrl: json['avatar_url'] as String?,
      memoryCount: (json['memory_count'] as int?) ?? 0,
      citiesVisited: (json['cities_visited'] as int?) ?? 0,
      countriesVisited: (json['countries_visited'] as int?) ?? 0,
    );
  }

  @override
  List<Object?> get props => [id, displayName, bio, avatarUrl, memoryCount, citiesVisited, countriesVisited];
}
