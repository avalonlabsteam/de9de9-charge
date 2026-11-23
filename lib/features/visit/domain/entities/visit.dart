import 'package:de9de9_scanner/features/visit/domain/entities/offers.dart';
import 'package:de9de9_scanner/features/visit/domain/entities/professional.dart';
import 'package:equatable/equatable.dart';

/// A scan of a pro's QR code: who they are and what may be sold to them.
/// Valid 30 minutes; several sales may be made on it while it is.
class Visit extends Equatable {
  const Visit({
    required this.visitId,
    required this.scannedAt,
    required this.expiresAt,
    required this.deadline,
    required this.professional,
    required this.plans,
    this.coinRange,
  });

  final String visitId;

  /// As the server wrote them (UTC).
  final DateTime scannedAt;
  final DateTime expiresAt;

  /// When the visit expires on this phone's clock: the server's validity
  /// window counted from when the answer arrived, so a phone set to the wrong
  /// time still counts down correctly.
  final DateTime deadline;

  final Professional professional;

  /// Null when the server offers no coins on this visit.
  final CoinRange? coinRange;
  final List<Plan> plans;

  bool isExpiredAt(DateTime now) => !now.isBefore(deadline);

  Duration remainingAt(DateTime now) {
    final left = deadline.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  bool get hasOffers => coinRange != null || plans.isNotEmpty;

  Visit copyWith({Professional? professional, List<Plan>? plans}) => Visit(
    visitId: visitId,
    scannedAt: scannedAt,
    expiresAt: expiresAt,
    deadline: deadline,
    professional: professional ?? this.professional,
    coinRange: coinRange,
    plans: plans ?? this.plans,
  );

  @override
  List<Object?> get props => [
    visitId,
    scannedAt,
    expiresAt,
    deadline,
    professional,
    coinRange,
    plans,
  ];
}
