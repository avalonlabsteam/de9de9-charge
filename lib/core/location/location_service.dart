import 'package:de9de9_scanner/core/utils/app_logger.dart';
import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';

final class GeoPoint extends Equatable {
  const GeoPoint(this.latitude, this.longitude);
  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [latitude, longitude];
}

/// The phone's position, for the admin's review of a scan. Optional by
/// design: it **never** blocks a scan and never throws. The position is
/// looked up in the background ([warmUp]) and a scan takes whatever is known
/// at that moment ([lastKnown]).
class LocationService {
  GeoPoint? _last;
  Future<void>? _warming;
  bool _permissionAsked = false;

  /// What is known now, without waiting.
  GeoPoint? get lastKnown => _last;

  /// Starts a lookup if none is running. Asks for the permission once per
  /// launch, only if it was never answered.
  Future<void> warmUp() =>
      _warming ??= _lookUp().whenComplete(() => _warming = null);

  Future<void> _lookUp() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && !_permissionAsked) {
        _permissionAsked = true;
        permission = await Geolocator.requestPermission();
      }
      if (permission != LocationPermission.whileInUse &&
          permission != LocationPermission.always) {
        return;
      }

      final cached = await Geolocator.getLastKnownPosition();
      if (cached != null) _last = GeoPoint(cached.latitude, cached.longitude);

      final fresh = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      _last = GeoPoint(fresh.latitude, fresh.longitude);
    } catch (e) {
      // No position is a normal outcome (indoors, refused, timed out).
      AppLogger.d('[Location] no position: $e');
    }
  }
}
