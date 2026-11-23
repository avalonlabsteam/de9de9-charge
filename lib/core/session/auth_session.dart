import 'package:de9de9_scanner/core/error/exceptions.dart';
import 'package:de9de9_scanner/core/l10n/app_strings.dart';
import 'package:de9de9_scanner/core/session/session_tokens.dart';
import 'package:de9de9_scanner/core/session/token_storage.dart';
import 'package:flutter/foundation.dart';

enum SessionStatus { unknown, authenticated, unauthenticated }

/// Whether the agent is signed in. The router listens to it: closing the
/// session from anywhere (the interceptor on a suspension, the logout button)
/// sends the app back to the login screen.
///
/// It is also the only writer of the tokens, so a refresh that lands after a
/// sign-out cannot bring a dead session back.
class AuthSession extends ChangeNotifier {
  AuthSession(this._storage);

  final TokenStorage _storage;

  SessionStatus _status = SessionStatus.unknown;
  String? _agentId;
  String? _notice;

  SessionStatus get status => _status;
  bool get isAuthenticated => _status == SessionStatus.authenticated;

  /// The signed-in agent's id.
  String? get agentId => _agentId;

  /// Reads the stored session at launch.
  Future<void> restore() async {
    final tokens = await _storage.read();
    _agentId = tokens?.agentId;
    _setStatus(
      tokens == null
          ? SessionStatus.unauthenticated
          : SessionStatus.authenticated,
    );
  }

  /// After a successful login.
  Future<void> open(SessionTokens tokens) async {
    await _storage.write(tokens);
    _agentId = tokens.agentId;
    _notice = null;
    _setStatus(SessionStatus.authenticated);
  }

  Future<SessionTokens?> readTokens() => _storage.read();

  /// After a refresh. Ignored once the session is closed.
  Future<void> updateTokens(SessionTokens tokens) async {
    if (!isAuthenticated) return;
    await _storage.write(tokens);
  }

  /// Ends the session. Safe to call several times (concurrent 401s): only the
  /// first one counts.
  Future<void> close(SignOutReason reason, {String? message}) async {
    if (_status == SessionStatus.unauthenticated) return;
    _agentId = null;
    _notice = switch (reason) {
      SignOutReason.userRequested => null,
      SignOutReason.sessionExpired => message ?? AppStrings.errorSessionExpired,
      SignOutReason.suspended => message ?? AppStrings.errorAccountSuspended,
    };
    _setStatus(SessionStatus.unauthenticated);
    await _storage.clear();
  }

  /// Why the agent was signed out, once (the login screen shows it).
  String? takeNotice() {
    final notice = _notice;
    _notice = null;
    return notice;
  }

  void _setStatus(SessionStatus status) {
    if (_status == status) return;
    _status = status;
    notifyListeners();
  }
}
