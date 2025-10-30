import 'package:snaprent/core/models/auth/user.dart';

class AuthState {
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;
  final int availableToken;
  final String userId;
  final User? user;

  AuthState({
    required this.accessToken,
    required this.refreshToken,
    required this.availableToken,
    required this.expiresAt,
    required this.userId,
    this.user,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  bool get isAuthenticated => accessToken.isNotEmpty && !isExpired;

  bool get willExpireSoon =>
      DateTime.now().add(const Duration(minutes: 1)).isAfter(expiresAt);

  AuthState copyWith({
    String? accessToken,
    String? refreshToken,
    int? availableToken,
    DateTime? expiresAt,
    String? userId,
    User? user,
    bool? isForbidden,
  }) {
    return AuthState(
      accessToken: accessToken ?? this.accessToken,
      availableToken: availableToken ?? this.availableToken,
      refreshToken: refreshToken ?? this.refreshToken,
      expiresAt: expiresAt ?? this.expiresAt,
      userId: userId ?? this.userId,
      user: user ?? this.user,
    );
  }

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'availableToken': availableToken,
    'expiresAt': expiresAt.toIso8601String(),
    'userId': userId,
    'user': user?.toJson(),
  };

  factory AuthState.fromJson(Map<String, dynamic> json) {
    return AuthState(
      accessToken: json['accessToken'] as String,
      availableToken: json['availableToken'] as int,
      refreshToken: json['refreshToken'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      userId: json['userId'] as String,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }
}
