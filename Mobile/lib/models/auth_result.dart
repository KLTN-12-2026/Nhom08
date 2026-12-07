// lib/models/auth_result.dart
import 'user.dart';

/// Result of authentication operations
class AuthResult {
  final bool success;
  final String message;
  final User? user;
  final String? accessToken;
  final String? refreshToken;
  final DateTime? expiresAt;

  const AuthResult._({
    required this.success,
    required this.message,
    this.user,
    this.accessToken,
    this.refreshToken,
    this.expiresAt,
  });

  /// Create successful authentication result
  factory AuthResult.success({
    String message = 'Authentication successful',
    User? user,
    String? accessToken,
    String? refreshToken,
    DateTime? expiresAt,
  }) {
    return AuthResult._(
      success: true,
      message: message,
      user: user,
      accessToken: accessToken,
      refreshToken: refreshToken,
      expiresAt: expiresAt,
    );
  }

  /// Create failed authentication result
  factory AuthResult.failure({
    required String message,
    User? user,
  }) {
    return AuthResult._(
      success: false,
      message: message,
      user: user,
    );
  }

  /// Check if user has valid tokens
  bool get hasValidTokens =>
      accessToken != null &&
      refreshToken != null &&
      (expiresAt == null || expiresAt!.isAfter(DateTime.now()));

  /// Check if tokens are expired
  bool get isTokenExpired =>
      expiresAt != null && expiresAt!.isBefore(DateTime.now());

  /// Get remaining token validity time
  Duration? get remainingValidity {
    if (expiresAt == null) return null;
    final remaining = expiresAt!.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Business rule: Check if user can access protected resources
  bool get canAccessProtectedResources =>
      success && user != null && hasValidTokens && !isTokenExpired;

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    return AuthResult._(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      accessToken: json['access_token'],
      refreshToken: json['refresh_token'],
      expiresAt: json['expires_at'] != null
          ? DateTime.tryParse(json['expires_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'user': user?.toJson(),
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'expires_at': expiresAt?.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'AuthResult(success: $success, message: $message, user: ${user?.displayName})';
  }
}
