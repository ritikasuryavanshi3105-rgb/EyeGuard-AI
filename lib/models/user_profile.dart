/// User Profile Data Model
class UserProfile {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String avatarUrl;
  final int totalScans;
  final int healthScore;
  final bool darkModeEnabled;
  final bool notificationsEnabled;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.avatarUrl,
    required this.totalScans,
    required this.healthScore,
    this.darkModeEnabled = false,
    this.notificationsEnabled = true,
  });

  // TODO: Connect with FastAPI User Endpoint
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] ?? '',
      name: json['name'] ?? 'User',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      avatarUrl: json['avatar_url'] ?? '',
      totalScans: json['total_scans'] ?? 0,
      healthScore: json['health_score'] ?? 85,
      darkModeEnabled: json['dark_mode_enabled'] ?? false,
      notificationsEnabled: json['notifications_enabled'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'avatar_url': avatarUrl,
      'total_scans': totalScans,
      'health_score': healthScore,
      'dark_mode_enabled': darkModeEnabled,
      'notifications_enabled': notificationsEnabled,
    };
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? avatarUrl,
    int? totalScans,
    int? healthScore,
    bool? darkModeEnabled,
    bool? notificationsEnabled,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      totalScans: totalScans ?? this.totalScans,
      healthScore: healthScore ?? this.healthScore,
      darkModeEnabled: darkModeEnabled ?? this.darkModeEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}
