import 'package:equatable/equatable.dart';

/// The agent's tokens. There is one refresh token per account: signing in on
/// a second phone makes this one's next refresh fail.
final class SessionTokens extends Equatable {
  const SessionTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.agentId,
    this.accessTokenExpiry,
  });

  final String accessToken;
  final String refreshToken;

  /// Whose tokens these are (scopes data kept on the phone, like a pending
  /// sale, to the agent who made it).
  final String agentId;

  /// UTC. Informational: the interceptor refreshes on the server's 401.
  final DateTime? accessTokenExpiry;

  SessionTokens copyWith({
    String? accessToken,
    String? refreshToken,
    DateTime? accessTokenExpiry,
  }) => SessionTokens(
    accessToken: accessToken ?? this.accessToken,
    refreshToken: refreshToken ?? this.refreshToken,
    agentId: agentId,
    accessTokenExpiry: accessTokenExpiry ?? this.accessTokenExpiry,
  );

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'agentId': agentId,
    'accessTokenExpiry': accessTokenExpiry?.toIso8601String(),
  };

  static SessionTokens? tryFromJson(Map<String, dynamic> json) {
    final access = json['accessToken'];
    final refresh = json['refreshToken'];
    final agentId = json['agentId'];
    if (access is! String || refresh is! String || agentId is! String) {
      return null;
    }
    final expiry = json['accessTokenExpiry'];
    return SessionTokens(
      accessToken: access,
      refreshToken: refresh,
      agentId: agentId,
      accessTokenExpiry: expiry is String ? DateTime.tryParse(expiry) : null,
    );
  }

  @override
  List<Object?> get props => [
    accessToken,
    refreshToken,
    agentId,
    accessTokenExpiry,
  ];

  @override
  String toString() =>
      'SessionTokens(agent: $agentId, expiry: $accessTokenExpiry)';
}
