import 'package:de9de9_scanner/features/sale/domain/entities/sale_item.dart';
import 'package:de9de9_scanner/features/visit/domain/entities/visit.dart';
import 'package:equatable/equatable.dart';

/// A sale on the confirm screen: everything needed to show it and to send it,
/// so it can be resumed after the app was killed.
class SaleDraft extends Equatable {
  const SaleDraft({
    required this.visitId,
    required this.visitDeadline,
    required this.professionalId,
    required this.professionalDisplayName,
    required this.item,
    this.professionalPhotoUrl,
    this.idempotencyKey,
  });

  factory SaleDraft.forVisit(Visit visit, SaleItem item) => SaleDraft(
    visitId: visit.visitId,
    visitDeadline: visit.deadline,
    professionalId: visit.professional.id,
    professionalDisplayName: visit.professional.displayName,
    professionalPhotoUrl: visit.professional.photoUrl,
    item: item,
  );

  final String visitId;

  /// See `Visit.deadline`.
  final DateTime visitDeadline;

  /// Also what reloads the visit: the server accepts a bare pro id as QR.
  final String professionalId;

  /// "Yacine H.".
  final String professionalDisplayName;
  final String? professionalPhotoUrl;
  final SaleItem item;

  /// Created when the agent taps "Confirmer", kept until a receipt comes back
  /// and sent again on every retry. Null before the first tap. Once set, the
  /// sale (quantity included) can no longer change.
  final String? idempotencyKey;

  /// The request may already be on the server.
  bool get isKeyed => idempotencyKey != null;

  bool isVisitExpiredAt(DateTime now) => !now.isBefore(visitDeadline);

  SaleDraft withKey(String key) => _copy(key: key);
  SaleDraft withoutKey() => _copy(key: null);

  /// Another quantity; only before the first tap.
  SaleDraft withItem(SaleItem value) {
    assert(!isKeyed, 'A keyed sale cannot change');
    return _copy(key: idempotencyKey, item: value);
  }

  SaleDraft _copy({required String? key, SaleItem? item}) => SaleDraft(
    visitId: visitId,
    visitDeadline: visitDeadline,
    professionalId: professionalId,
    professionalDisplayName: professionalDisplayName,
    professionalPhotoUrl: professionalPhotoUrl,
    item: item ?? this.item,
    idempotencyKey: key,
  );

  @override
  List<Object?> get props => [
    visitId,
    visitDeadline,
    professionalId,
    professionalDisplayName,
    professionalPhotoUrl,
    item,
    idempotencyKey,
  ];
}
