import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../domain/my_bike_models.dart';

/// Live state for an explicit, supplementary GPS ride tracking session.
///
/// GPS tracking is strictly opt-in: it NEVER starts automatically on startup,
/// dashboard open, or odometer input screen open.
@immutable
class ActiveGpsRideState {
  const ActiveGpsRideState({
    required this.isTracking,
    this.startedAt,
    this.distanceKm = 0.0,
    this.elapsedSeconds = 0,
    this.pointCount = 0,
    this.errorMessage,
  });

  const ActiveGpsRideState.idle({this.errorMessage})
    : isTracking = false,
      startedAt = null,
      distanceKm = 0.0,
      elapsedSeconds = 0,
      pointCount = 0;

  final bool isTracking;
  final DateTime? startedAt;
  final double distanceKm;
  final int elapsedSeconds;
  final int pointCount;
  final String? errorMessage;

  Duration get elapsed => Duration(seconds: elapsedSeconds);
}

@immutable
class CompletedGpsRideSession {
  const CompletedGpsRideSession({
    required this.startedAt,
    required this.endedAt,
    required this.distanceKm,
    required this.durationSeconds,
    required this.pointCount,
  });

  final DateTime startedAt;
  final DateTime endedAt;
  final double distanceKm;
  final int durationSeconds;
  final int pointCount;
}

/// Battery-efficient GPS ride tracking controller using `geolocator` with
/// distance filtering, jump-noise rejection, and guaranteed stream disposal.
class MyBikeGpsTrackerController extends Notifier<ActiveGpsRideState> {
  static const double _maxAcceptedAccuracyMeters = 45.0;
  static const double _minSegmentMeters = 8.0;
  static const double _maxSegmentMeters = 1500.0;

  StreamSubscription<Position>? _positionSub;
  Timer? _elapsedTimer;
  Position? _lastAcceptedPosition;

  @override
  ActiveGpsRideState build() {
    ref.onDispose(_disposeResources);
    return const ActiveGpsRideState.idle();
  }

  /// Explicitly requests location permission and starts GPS tracking ONLY when
  /// the user presses "Start GPS Ride".
  Future<bool> startTracking() async {
    if (state.isTracking) return true;

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        state = const ActiveGpsRideState.idle(
          errorMessage: 'Location services are turned off on this device.',
        );
        return false;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        state = const ActiveGpsRideState.idle(
          errorMessage:
              'Location permission is required only for optional GPS ride tracking.',
        );
        return false;
      }

      final startedAt = DateTime.now();
      _lastAcceptedPosition = null;
      state = ActiveGpsRideState(
        isTracking: true,
        startedAt: startedAt,
        distanceKm: 0.0,
        elapsedSeconds: 0,
        pointCount: 0,
      );

      _elapsedTimer?.cancel();
      _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!state.isTracking || state.startedAt == null) return;
        final seconds = DateTime.now().difference(state.startedAt!).inSeconds;
        state = ActiveGpsRideState(
          isTracking: true,
          startedAt: state.startedAt,
          distanceKm: state.distanceKm,
          elapsedSeconds: seconds < 0 ? 0 : seconds,
          pointCount: state.pointCount,
        );
      });

      const settings = LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 15,
      );
      _positionSub = Geolocator.getPositionStream(locationSettings: settings)
          .listen(
            _onPositionUpdate,
            onError: (Object error) {
              debugPrint('My Bike GPS stream error: $error');
            },
          );

      return true;
    } catch (error) {
      _disposeResources();
      state = ActiveGpsRideState.idle(
        errorMessage: 'Unable to start GPS tracking: $error',
      );
      return false;
    }
  }

  void _onPositionUpdate(Position position) {
    if (!state.isTracking) return;
    if (position.accuracy > _maxAcceptedAccuracyMeters) return;

    final previous = _lastAcceptedPosition;
    if (previous == null) {
      _lastAcceptedPosition = position;
      state = ActiveGpsRideState(
        isTracking: true,
        startedAt: state.startedAt,
        distanceKm: state.distanceKm,
        elapsedSeconds: state.elapsedSeconds,
        pointCount: state.pointCount + 1,
      );
      return;
    }

    final segmentMeters = Geolocator.distanceBetween(
      previous.latitude,
      previous.longitude,
      position.latitude,
      position.longitude,
    );

    if (segmentMeters < _minSegmentMeters ||
        segmentMeters > _maxSegmentMeters) {
      return;
    }

    _lastAcceptedPosition = position;
    final nextKm = BikeMetricsFormatter.roundKm(
      state.distanceKm + (segmentMeters / 1000.0),
    );
    state = ActiveGpsRideState(
      isTracking: true,
      startedAt: state.startedAt,
      distanceKm: nextKm,
      elapsedSeconds: state.elapsedSeconds,
      pointCount: state.pointCount + 1,
    );
  }

  /// Stops active GPS tracking, disposes resources immediately, and returns
  /// the recorded ride summary for persistence.
  CompletedGpsRideSession? stopTracking() {
    if (!state.isTracking || state.startedAt == null) {
      _disposeResources();
      state = const ActiveGpsRideState.idle();
      return null;
    }

    final startedAt = state.startedAt!;
    final endedAt = DateTime.now();
    final durationSeconds = endedAt
        .difference(startedAt)
        .inSeconds
        .clamp(0, 86400 * 7);
    final session = CompletedGpsRideSession(
      startedAt: startedAt,
      endedAt: endedAt,
      distanceKm: BikeMetricsFormatter.roundKm(state.distanceKm),
      durationSeconds: durationSeconds,
      pointCount: state.pointCount,
    );

    _disposeResources();
    state = const ActiveGpsRideState.idle();
    return session;
  }

  /// Discards the active GPS ride and frees GPS/timer resources immediately.
  void cancelTracking() {
    _disposeResources();
    state = const ActiveGpsRideState.idle();
  }

  void _disposeResources() {
    _positionSub?.cancel();
    _positionSub = null;
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    _lastAcceptedPosition = null;
  }
}

final myBikeGpsTrackerProvider =
    NotifierProvider<MyBikeGpsTrackerController, ActiveGpsRideState>(
      MyBikeGpsTrackerController.new,
    );
