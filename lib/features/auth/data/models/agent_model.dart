import 'package:de9de9_scanner/core/utils/json_read.dart';
import 'package:de9de9_scanner/features/auth/domain/entities/agent.dart';

class AgentModel extends Agent {
  const AgentModel({
    required super.id,
    required super.code,
    required super.firstName,
    required super.lastName,
    required super.email,
    required super.phoneNumber,
    required super.commissionRatePercent,
    super.photoUrl,
    super.maxSaleDzd,
    super.dailyCashLimitDzd,
    super.wilayaId,
  });

  factory AgentModel.fromJson(Map<String, dynamic> json) => AgentModel(
    id: json.string('id'),
    code: json.string('code'),
    firstName: json.string('firstName'),
    lastName: json.string('lastName'),
    email: json.string('email'),
    phoneNumber: json.string('phoneNumber'),
    photoUrl: json.stringOrNull('photoUrl'),
    commissionRatePercent: json.numberOrNull('commissionRatePercent') ?? 0,
    maxSaleDzd: json.integerOrNull('maxSaleDzd'),
    dailyCashLimitDzd: json.integerOrNull('dailyCashLimitDzd'),
    wilayaId: json.integerOrNull('wilayaId'),
  );
}
