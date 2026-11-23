import 'dart:convert';

import 'package:equatable/equatable.dart';

/// The agent's tokens on this phone. The server keeps one session per phone
/// (see `AppInstall`): signing in on another phone leaves this one alone.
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

  /// When the access token expires, on **this phone's clock** (UTC): when it
  /// was received plus its lifetime (see [localExpiryOf]). The interceptor
  /// refreshes shortly before. Null when unknown: the server's 401 then
  /// triggers the refresh.
  final DateTime? accessTokenExpiry;

  /// Whether the access token expires within [margin] (false when unknown).
  bool expiresWithin(Duration margin, {DateTime? now}) {
    final expiry = accessTokenExpiry;
    if (expiry == null) return false;
    return !(now ?? DateTime.now()).toUtc().add(margin).isBefore(expiry);
  }

  /// [receivedAt] plus the token's lifetime (its `exp` minus its `nbf`, both
  /// server times), so a phone whose clock is wrong still refreshes on time.
  /// Null when the token can't be read.
  static DateTime? localExpiryOf(
    String accessToken, {
    required DateTime receivedAt,
  }) {
    final parts = accessToken.split('.');
    if (parts.length != 3) return null;
    try {
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      if (payload is! Map) return null;
      final exp = payload['exp'];
      final start = payload['nbf'] ?? payload['iat'];
      if (exp is! num || start is! num || exp <= start) return null;
      return receivedAt.toUtc().add(Duration(seconds: (exp - start).floor()));
    } on FormatException {
      return null;
    }
  }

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
