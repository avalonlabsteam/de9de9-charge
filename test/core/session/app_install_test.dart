import 'package:de9de9_scanner/core/session/app_install.dart';
import 'package:de9de9_scanner/core/utils/app_logger.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  setUp(() => AppLogger.enabled = false);

  test('made once, then the same one at every launch', () async {
    final secure = FakeSecureStorage();
    var made = 0;
    String newId() => 'install-${++made}-0000-0000';

    final first = await AppInstall.load(
      secure,
      newId: newId,
      platform: 'android',
    );
    final second = await AppInstall.load(
      secure,
      newId: newId,
      platform: 'android',
    );

    expect(first.id, 'install-1-0000-0000');
    expect(second.id, first.id);
    expect(made, 1);
    expect(first.toJson(), {
      'installId': 'install-1-0000-0000',
      'platform': 'android',
    });
  });

  test('the build version is sent when known, left out when not', () async {
    final known = await AppInstall.load(
      FakeSecureStorage(),
      newId: () => 'install-0000-0001',
      platform: 'android',
      version: '1.3.0+12',
    );
    final unknown = await AppInstall.load(
      FakeSecureStorage(),
      newId: () => 'install-0000-0002',
      platform: 'ios',
    );

    expect(known.toJson(), {
      'installId': 'install-0000-0001',
      'platform': 'android',
      'appVersion': '1.3.0+12',
    });
    expect(unknown.toJson().containsKey('appVersion'), isFalse);
  });

  test('a read that fails for a moment keeps the stored id', () async {
    final secure = FakeSecureStorage(failReads: 1)
      ..values['scanner.install.v1'] = 'kept-install-id';

    final install = await AppInstall.load(
      secure,
      newId: () => 'other-install-id',
      platform: 'ios',
    );

    expect(install.id, 'kept-install-id');
  });

  test('a stored id the server would refuse is replaced', () async {
    final secure = FakeSecureStorage()
      ..values['scanner.install.v1'] = 'bad id!';

    final install = await AppInstall.load(
      secure,
      newId: () => 'fresh-install-id',
      platform: 'ios',
    );

    expect(install.id, 'fresh-install-id');
    expect(secure.values['scanner.install.v1'], 'fresh-install-id');
  });

  test('the default id is a UUID the server accepts', () async {
    final install = await AppInstall.load(
      FakeSecureStorage(),
      platform: 'android',
    );

    expect(install.id, matches(RegExp(r'^[A-Za-z0-9_-]{8,64}$')));
  });
}
