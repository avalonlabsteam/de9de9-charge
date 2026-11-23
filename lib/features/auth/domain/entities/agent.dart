import 'package:equatable/equatable.dart';

/// A De9de9 field sales agent ("commercial"), an external seller paid by
/// commission. Accounts are created by an admin; there is no sign-up.
class Agent extends Equatable {
  const Agent({
    required this.id,
    required this.code,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    required this.commissionRatePercent,
    this.photoUrl,
    this.maxSaleDzd,
    this.dailyCashLimitDzd,
    this.wilayaId,
  });

  final String id;

  /// e.g. `COM-0007`. Never changes; the pro sees it on their receipt.
  final String code;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String? photoUrl;

  /// What the agent keeps of each sale (10 by default; may be a decimal).
  final num commissionRatePercent;

  /// Largest single sale allowed, or null for no limit (set by the admin).
  final int? maxSaleDzd;

  /// Cash the agent may collect per day, commission included, or null.
  final int? dailyCashLimitDzd;
  final int? wilayaId;

  String get fullName => '$firstName $lastName'.trim();

  @override
  List<Object?> get props => [
    id,
    code,
    firstName,
    lastName,
    email,
    phoneNumber,
    photoUrl,
    commissionRatePercent,
    maxSaleDzd,
    dailyCashLimitDzd,
    wilayaId,
  ];
}
