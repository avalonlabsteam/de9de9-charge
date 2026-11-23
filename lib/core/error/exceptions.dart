/// Why the app closed the agent's session.
enum SignOutReason {
  /// The agent tapped "Se déconnecter".
  userRequested,

  /// The refresh token was refused (expired, or the account signed in on
  /// another phone).
  sessionExpired,

  /// An admin suspended the agent (`ACCOUNT_SUSPENDED`).
  suspended,
}

/// Thrown inside the HTTP pipeline when the session cannot go on. The request
/// that carried it was not applied by the server.
final class SessionEndedException implements Exception {
  const SessionEndedException(this.reason, {this.message});

  final SignOutReason reason;

  /// The server's French message, when it gave one.
  final String? message;

  @override
  String toString() => 'SessionEndedException($reason, $message)';
}
