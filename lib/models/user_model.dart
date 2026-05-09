
class UserModel {
  final String id;
  final String email;
  final String name;
  final String? photoUrl;
  final int level;
  final int xp;
  final int totalXp;
  final DateTime createdAt;
  final DateTime lastActiveAt;
  final List<String> achievements;
  final Map<String, dynamic> preferences;
  final bool notificationsEnabled;
  final int credits;
  final List<String> unlockedNodes;
  final List<String> activeAugments;
  final DateTime? boosterExpiresAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.photoUrl,
    this.level = 1,
    this.xp = 0,
    this.totalXp = 0,
    required this.createdAt,
    required this.lastActiveAt,
    this.achievements = const [],
    this.preferences = const {},
    this.notificationsEnabled = true,
    this.credits = 0,
    this.unlockedNodes = const [],
    this.activeAugments = const [],
    this.boosterExpiresAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> data) {
    return UserModel(
      id: data['id'] ?? '',
      email: data['email'] ?? '',
      name: data['name'] ?? '',
      photoUrl: data['photoUrl'],
      level: data['level'] ?? 1,
      xp: data['xp'] ?? 0,
      totalXp: data['totalXp'] ?? 0,
      createdAt: DateTime.parse(data['createdAt']),
      lastActiveAt: DateTime.parse(data['lastActiveAt']),
      achievements: List<String>.from(data['achievements'] ?? []),
      preferences: Map<String, dynamic>.from(data['preferences'] ?? {}),
      notificationsEnabled: data['notificationsEnabled'] ?? true,
      credits: data['credits'] ?? 0,
      unlockedNodes: List<String>.from(data['unlockedNodes'] ?? []),
      activeAugments: List<String>.from(data['activeAugments'] ?? []),
      boosterExpiresAt: data['boosterExpiresAt'] != null 
          ? DateTime.parse(data['boosterExpiresAt']) 
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'name': name,
      'photoUrl': photoUrl,
      'level': level,
      'xp': xp,
      'totalXp': totalXp,
      'createdAt': createdAt.toIso8601String(),
      'lastActiveAt': lastActiveAt.toIso8601String(),
      'achievements': achievements,
      'preferences': preferences,
      'notificationsEnabled': notificationsEnabled,
      'credits': credits,
      'unlockedNodes': unlockedNodes,
      'activeAugments': activeAugments,
      'boosterExpiresAt': boosterExpiresAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toJson() {
    return toFirestore();
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? name,
    String? photoUrl,
    int? level,
    int? xp,
    int? totalXp,
    DateTime? createdAt,
    DateTime? lastActiveAt,
    List<String>? achievements,
    Map<String, dynamic>? preferences,
    bool? notificationsEnabled,
    int? credits,
    List<String>? unlockedNodes,
    List<String>? activeAugments,
    DateTime? boosterExpiresAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      totalXp: totalXp ?? this.totalXp,
      createdAt: createdAt ?? this.createdAt,
      lastActiveAt: lastActiveAt ?? this.lastActiveAt,
      achievements: achievements ?? this.achievements,
      preferences: preferences ?? this.preferences,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      credits: credits ?? this.credits,
      unlockedNodes: unlockedNodes ?? this.unlockedNodes,
      activeAugments: activeAugments ?? this.activeAugments,
      boosterExpiresAt: boosterExpiresAt ?? this.boosterExpiresAt,
    );
  }

  /// Calculate level based on total XP
  static int calculateLevel(int totalXp) {
    return (totalXp ~/ 100) + 1;
  }

  /// Calculate XP needed for next level
  int xpToNextLevel() {
    return (level * 100) - xp;
  }

  /// Calculate progress to next level (0.0 to 1.0)
  double levelProgress() {
    return xp / 100.0;
  }

  /// Add XP and update level if needed
  UserModel addXp(int amount) {
    final newTotalXp = totalXp + amount;
    final newLevel = calculateLevel(newTotalXp);
    final newXp = newTotalXp - ((newLevel - 1) * 100);
    
    // Level up reward: +100 N-Credits per level gained
    final levelsGained = newLevel - level;
    final additionalCredits = levelsGained > 0 ? levelsGained * 100 : 0;
    
    return copyWith(
      totalXp: newTotalXp,
      level: newLevel,
      xp: newXp,
      credits: credits + additionalCredits,
      lastActiveAt: DateTime.now(),
    );
  }

  /// Add credits
  UserModel addCredits(int amount) {
    return copyWith(
      credits: credits + amount,
      lastActiveAt: DateTime.now(),
    );
  }

  /// Spend credits
  UserModel spendCredits(int amount) {
    return copyWith(
      credits: credits - amount,
      lastActiveAt: DateTime.now(),
    );
  }

  /// Unlock a Tech Tree node
  UserModel unlockNode(String nodeId, int cost) {
    if (unlockedNodes.contains(nodeId)) return this;
    return copyWith(
      credits: credits - cost,
      unlockedNodes: [...unlockedNodes, nodeId],
      lastActiveAt: DateTime.now(),
    );
  }

  /// Install / Purchase an Augment
  UserModel installAugment(String augmentId, int cost) {
    if (activeAugments.contains(augmentId)) return this;
    return copyWith(
      credits: credits - cost,
      activeAugments: [...activeAugments, augmentId],
      lastActiveAt: DateTime.now(),
    );
  }

  /// Check if user has specific achievement
  bool hasAchievement(String achievementId) {
    return achievements.contains(achievementId);
  }

  /// Add achievement to user
  UserModel addAchievement(String achievementId) {
    if (hasAchievement(achievementId)) return this;
    
    return copyWith(
      achievements: [...achievements, achievementId],
      lastActiveAt: DateTime.now(),
    );
  }

  /// Update user preferences
  UserModel updatePreferences(Map<String, dynamic> newPreferences) {
    return copyWith(
      preferences: {...preferences, ...newPreferences},
      lastActiveAt: DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, email: $email, level: $level, xp: $xp)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
