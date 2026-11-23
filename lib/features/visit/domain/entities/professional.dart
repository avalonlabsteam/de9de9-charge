import 'package:equatable/equatable.dart';

/// The pro's current plan, or null on [Professional.subscription] when they
/// have none.
class CurrentSubscription extends Equatable {
  const CurrentSubscription({
    required this.subscriptionTypeId,
    required this.name,
    required this.isActive,
    this.expiresOn,
  });

  final int subscriptionTypeId;
  final String name;

  /// A calendar date (local midnight).
  final DateTime? expiresOn;
  final bool isActive;

  @override
  List<Object?> get props => [subscriptionTypeId, name, expiresOn, isActive];
}

/// The professional behind the scanned QR code, shown the minimal way: enough
/// to recognise them and sell. The API never sends their phone number, full
/// name or coin balance to this app.
class Professional extends Equatable {
  const Professional({
    required this.id,
    required this.displayName,
    this.photoUrl,
    this.wilaya,
    this.subscription,
  });

  final String id;

  /// First name plus the initial of the last name: "Yacine H.".
  final String displayName;
  final String? photoUrl;
  final String? wilaya;
  final CurrentSubscription? subscription;

  Professional copyWith({CurrentSubscription? subscription}) => Professional(
    id: id,
    displayName: displayName,
    photoUrl: photoUrl,
    wilaya: wilaya,
    subscription: subscription ?? this.subscription,
  );

  @override
  List<Object?> get props => [id, displayName, photoUrl, wilaya, subscription];
}
