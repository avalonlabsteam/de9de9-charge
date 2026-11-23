import 'dart:convert';

import 'package:de9de9_scanner/features/sale/data/models/sale_models.dart';
import 'package:de9de9_scanner/features/sale/domain/entities/sale_draft.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The sale without a receipt, one per agent (two agents may share a phone).
abstract interface class PendingSaleLocalDataSource {
  Future<SaleDraft?> read(String agentId);
  Future<void> write(String agentId, SaleDraft draft);
  Future<void> clear(String agentId);
}

class PendingSaleLocalDataSourceImpl implements PendingSaleLocalDataSource {
  const PendingSaleLocalDataSourceImpl(this._prefs);
  final SharedPreferences _prefs;

  static String _key(String agentId) => 'scanner.pendingSale.$agentId';

  @override
  Future<SaleDraft?> read(String agentId) async {
    final raw = _prefs.getString(_key(agentId));
    if (raw == null) return null;
    try {
      return PendingSaleModel.tryFromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  @override
  Future<void> write(String agentId, SaleDraft draft) async {
    final saved = await _prefs.setString(
      _key(agentId),
      jsonEncode(PendingSaleModel.toJson(draft)),
    );
    if (!saved) throw StateError('Could not keep the pending sale');
  }

  @override
  Future<void> clear(String agentId) => _prefs.remove(_key(agentId));
}
