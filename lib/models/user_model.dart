class UserModel {
  final String userId;
  final String email;
  final String displayName;
  final double latitude;
  final double longitude;
  final String location;
  final UserStats stats;

  UserModel({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.latitude,
    required this.longitude,
    required this.location,
    required this.stats,
  });

  factory UserModel.fromFirestore(Map<String, dynamic> data) {
    return UserModel(
      userId: data['userId'] ?? '',
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? '',
      latitude: data['latitude'] ?? 36.1627,
      longitude: data['longitude'] ?? -86.7816,
      location: data['location'] ?? 'Nashville, TN',
      stats: UserStats.fromMap(data['stats'] ?? {}),
    );
  }
}

class UserStats {
  final int plantsCount;
  final int streakDays;
  final int tasksCompleted;

  UserStats({
    required this.plantsCount,
    required this.streakDays,
    required this.tasksCompleted,
  });

  factory UserStats.fromMap(Map<String, dynamic> data) {
    return UserStats(
      plantsCount: data['plantsCount'] ?? 0,
      streakDays: data['streakDays'] ?? 0,
      tasksCompleted: data['tasksCompleted'] ?? 0,
    );
  }
}
