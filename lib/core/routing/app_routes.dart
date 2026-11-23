/// Every location of the app. Selling screens are children of home, so
/// "back" from any of them ends up on the agent's day.
abstract final class AppRoutes {
  static const login = '/login';
  static const home = '/home';

  /// Full-screen camera.
  static const scan = '/home/scan';

  /// The scanned pro and what can be sold (extra: `Visit`).
  static const visit = '/home/visit';

  /// Confirm, then receipt (extra: `ConfirmSaleArgs`).
  static const sale = '/home/sale';

  static const history = '/home/history';

  /// "Mon profil": identity, figures, photo, sign-out.
  static const profile = '/home/profile';

  /// The monthly statement.
  static const statement = '/home/statement';
}
