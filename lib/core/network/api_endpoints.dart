/// Paths of the scanner API, relative to `AppConfig.baseUrl`.
abstract final class ScannerApi {
  static const _root = '/api/v1/scanner';

  static const login = '$_root/auth/login';
  static const refresh = '$_root/auth/refresh';
  static const logout = '$_root/auth/logout';

  static const me = '$_root/me';
  static const todaySummary = '$_root/me/summary';
  static const mySales = '$_root/me/sales';
  static const myPhoto = '$_root/me/photo';
  static const myStatement = '$_root/me/statement';

  static const visits = '$_root/visits';
  static String visitSales(String visitId) =>
      '$_root/visits/${Uri.encodeComponent(visitId)}/sales';
}
