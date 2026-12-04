// lib/models/user.dart
class User {
  final String id;
  final String email;
  final String name;
  final String? phone;
  final String? avatar;
  final DateTime? createdAt;
  final bool isActive;
  final Wallet? wallet;
  final bool isLimit;
  final int placesLimit;

  // Premium status fields
  final bool isPremium;
  final DateTime? premiumUntil;
  final int? daysRemaining;

  const User({
    required this.id,
    required this.email,
    required this.name,
    this.phone,
    this.avatar,
    this.createdAt,
    this.isActive = true,
    this.wallet,
    this.isLimit = false,
    this.placesLimit = 0,
    this.isPremium = false,
    this.premiumUntil,
    this.daysRemaining,
  });

  /// Business rule: Check if user can perform actions
  bool get canPerformActions => isActive;

  /// Business rule: Check if user has complete profile
  bool get hasCompleteProfile =>
      email.isNotEmpty && name.isNotEmpty && phone != null && phone!.isNotEmpty;

  /// Business rule: Get user display name
  String get displayName {
    if (name.isNotEmpty) return name;
    if (email.isNotEmpty) return email.split('@').first;
    return 'User';
  }

  /// Business rule: Check if user is recently created (within 7 days)
  bool get isRecentlyCreated {
    if (createdAt == null) return false;
    final daysSinceCreation = DateTime.now().difference(createdAt!).inDays;
    return daysSinceCreation <= 7;
  }

  /// Create a copy with updated fields
  User copyWith({
    String? id,
    String? email,
    String? name,
    String? phone,
    String? avatar,
    DateTime? createdAt,
    bool? isActive,
    Wallet? wallet,
    bool? isLimit,
    int? placesLimit,
    bool? isPremium,
    DateTime? premiumUntil,
    int? daysRemaining,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      wallet: wallet ?? this.wallet,
      isLimit: isLimit ?? this.isLimit,
      placesLimit: placesLimit ?? this.placesLimit,
      isPremium: isPremium ?? this.isPremium,
      premiumUntil: premiumUntil ?? this.premiumUntil,
      daysRemaining: daysRemaining ?? this.daysRemaining,
    );
  }

  /// Convert to JSON for storage/transmission
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'phone': phone,
      'avatar': avatar,
      'created_at': createdAt?.toIso8601String(),
      'is_active': isActive,
      'wallet': wallet?.toJson(),
      'is_limit': isLimit,
      'places_limit': placesLimit,
      'is_premium': isPremium,
      'premium_until': premiumUntil?.toIso8601String(),
      'days_remaining': daysRemaining,
    };
  }

  /// Create from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    final phoneValue = json['phone'] ?? json['phone_number'];
    final isActiveValue = json['is_active'] ?? json['active'];
    final placesLimitValue = json['places_limit'] ??
        json['placesLimit'] ??
        json['places_limit_count'];
    final walletJson = json['wallet'];
    return User(
      id: json['id']?.toString() ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? json['username'] ?? '',
      phone: phoneValue,
      avatar: json['avatar'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      isActive: isActiveValue ?? true,
      wallet: walletJson is Map<String, dynamic>
          ? Wallet.fromJson(walletJson)
          : null,
      isLimit: json['is_limit'] ?? json['limit'] ?? false,
      placesLimit: placesLimitValue is String
          ? int.tryParse(placesLimitValue) ?? 0
          : (placesLimitValue ?? 0),
      isPremium: json['is_premium'] ?? false,
      premiumUntil: json['premium_until'] != null
          ? DateTime.tryParse(json['premium_until'])
          : null,
      daysRemaining: json['days_remaining'],
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          email == other.email;

  @override
  int get hashCode => id.hashCode ^ email.hashCode;

  @override
  String toString() {
    return 'User(id: $id, email: $email, name: $name)';
  }
}

class Wallet {
  final int points;
  final int level;
  final int totalEarned;
  final int totalSpent;

  const Wallet({
    this.points = 0,
    this.level = 1,
    this.totalEarned = 0,
    this.totalSpent = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'points': points,
      'level': level,
      'total_earned': totalEarned,
      'total_spent': totalSpent,
    };
  }

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      points: json['points'] ?? 0,
      level: json['level'] ?? 1,
      totalEarned: json['total_earned'] ?? 0,
      totalSpent: json['total_spent'] ?? 0,
    );
  }
}
