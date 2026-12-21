/// The `code` of a refused scanner call: `{ "success": false, "code", "message" }`.
///
/// The `message` is French and shown as is; the code drives behaviour.
enum ApiErrorCode {
  invalidCredentials('INVALID_CREDENTIALS'),
  lockedOut('LOCKED_OUT'),
  accountSuspended('ACCOUNT_SUSPENDED'),
  qrInvalid('QR_INVALID'),
  proNotFound('PRO_NOT_FOUND'),
  proUnavailable('PRO_UNAVAILABLE'),
  proEntreprise('PRO_ENTREPRISE'),
  visitNotFound('VISIT_NOT_FOUND'),
  visitExpired('VISIT_EXPIRED'),
  invalidSale('INVALID_SALE'),
  validation('VALIDATION'),
  coinsOutOfRange('COINS_OUT_OF_RANGE'),
  coinsNotInStep('COINS_NOT_IN_STEP'),
  planUnavailable('PLAN_UNAVAILABLE'),
  limitPerSale('LIMIT_PER_SALE'),
  limitDaily('LIMIT_DAILY'),
  idempotencyConflict('IDEMPOTENCY_CONFLICT'),

  /// The refresh token is unknown, was replaced by a newer sign-in on this
  /// phone, or was sent from another phone.
  sessionInvalid('SESSION_INVALID'),

  /// This phone's session was ended: signed out, ended by an admin, a new
  /// password, or the account reactivated after a suspension.
  sessionRevoked('SESSION_REVOKED'),

  /// The app was not used for 30 days.
  sessionExpired('SESSION_EXPIRED'),

  /// No code, or one this build does not know.
  unknown('');

  const ApiErrorCode(this.wire);

  /// The value as the server writes it.
  final String wire;

  static ApiErrorCode parse(Object? raw) {
    if (raw is! String || raw.isEmpty) return ApiErrorCode.unknown;
    final upper = raw.toUpperCase();
    for (final code in values) {
      if (code.wire == upper) return code;
    }
    return ApiErrorCode.unknown;
  }

  /// What may be sold changed since the scan (the admin changed the coin
  /// range, the plan is no longer offered): load the visit again.
  bool get requiresVisitReload => switch (this) {
    coinsOutOfRange || coinsNotInStep || planUnavailable => true,
    _ => false,
  };

  /// The server ended this phone's session (a `401` that a refresh cannot
  /// fix): sign out and show its message.
  bool get endsSession => switch (this) {
    sessionInvalid || sessionRevoked || sessionExpired => true,
    _ => false,
  };

  /// The scan must be done again: the visit is gone or the QR led nowhere.
  bool get requiresRescan => switch (this) {
    qrInvalid ||
    proNotFound ||
    proUnavailable ||
    proEntreprise ||
    visitNotFound ||
    visitExpired => true,
    _ => false,
  };
}
