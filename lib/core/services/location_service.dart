import 'dart:async';

import 'package:bhabin_radar/core/permissions/device_permission_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

class Coordinates {
  const Coordinates({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  bool get isZero => latitude == 0 && longitude == 0;

  bool get isValid =>
      !latitude.isNaN &&
      !longitude.isNaN &&
      !latitude.isInfinite &&
      !longitude.isInfinite &&
      !isZero &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;
}

enum GpsAvailability { available, serviceDisabled, unavailable, error }

enum LocationReadStatus {
  success,
  permissionDenied,
  permissionPermanentlyDenied,
  locationServicesDisabled,
  gpsUnavailable,
  invalidCoordinates,
  deviceError,
}

class LocationReadResult {
  const LocationReadResult.success(this.coordinates)
    : status = LocationReadStatus.success,
      message = null;

  const LocationReadResult.failure({
    required this.status,
    required this.message,
  }) : coordinates = null;

  final LocationReadStatus status;
  final Coordinates? coordinates;
  final String? message;
}

abstract class LocationGateway {
  Future<GpsAvailability> checkGpsAvailability();

  Future<Coordinates?> getCurrentCoordinates();
}

class MethodChannelLocationGateway implements LocationGateway {
  MethodChannelLocationGateway({MethodChannel? channel})
    : channel = channel ?? const MethodChannel('bhabin_radar/device_location');

  final MethodChannel channel;

  @override
  Future<GpsAvailability> checkGpsAvailability() async {
    try {
      final result = await channel.invokeMethod<Object?>(
        'checkGpsAvailability',
      );
      switch (result?.toString()) {
        case 'available':
          return GpsAvailability.available;
        case 'serviceDisabled':
          return GpsAvailability.serviceDisabled;
        default:
          return GpsAvailability.unavailable;
      }
    } on MissingPluginException {
      return GpsAvailability.unavailable;
    } on PlatformException {
      return GpsAvailability.error;
    }
  }

  @override
  Future<Coordinates?> getCurrentCoordinates() async {
    try {
      final result = await channel.invokeMethod<Map<Object?, Object?>>(
        'getLocation',
      );
      if (result == null) {
        return null;
      }
      final latitude = result['latitude'];
      final longitude = result['longitude'];
      if (latitude is! num || longitude is! num) {
        return null;
      }
      return Coordinates(
        latitude: latitude.toDouble(),
        longitude: longitude.toDouble(),
      );
    } on MissingPluginException {
      throw const LocationServiceException(
        'Location handler is not available on this device.',
      );
    } on PlatformException catch (error) {
      throw LocationServiceException(
        error.message ?? 'The location could not be obtained.',
      );
    }
  }
}

class GeolocatorLocationGateway implements LocationGateway {
  const GeolocatorLocationGateway();

  @override
  Future<GpsAvailability> checkGpsAvailability() async {
    if (kIsWeb) {
      return GpsAvailability.available;
    }
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      return enabled
          ? GpsAvailability.available
          : GpsAvailability.serviceDisabled;
    } catch (error, stackTrace) {
      debugPrint('Check GPS availability error: $error\n$stackTrace');
      return GpsAvailability.error;
    }
  }

  @override
  Future<Coordinates?> getCurrentCoordinates() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return Coordinates(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on TimeoutException catch (error, stackTrace) {
      debugPrint('Location timeout error: $error\n$stackTrace');
      throw const LocationServiceException(
        'Location request timed out. Please try again.',
      );
    } on LocationServiceDisabledException catch (error, stackTrace) {
      debugPrint('Location service disabled: $error\n$stackTrace');
      throw const LocationServiceException(
        'Location services are disabled. Enable GPS to continue.',
      );
    } on PermissionDeniedException catch (error, stackTrace) {
      debugPrint('Location permission denied: $error\n$stackTrace');
      throw const LocationServiceException(
        'Location permission is required to obtain GPS coordinates.',
      );
    } catch (error, stackTrace) {
      debugPrint('Get current coordinates error: $error\n$stackTrace');
      throw const LocationServiceException(
        'The location could not be obtained.',
      );
    }
  }
}

class LocationService {
  LocationService({
    LocationGateway? gateway,
    DevicePermissionService? permissionService,
  }) : gateway = gateway ?? const GeolocatorLocationGateway(),
       permissionService = permissionService ?? DevicePermissionService();

  final LocationGateway gateway;
  final DevicePermissionService permissionService;

  bool isValidCoordinates(Coordinates? coordinates) {
    return coordinates != null && coordinates.isValid;
  }

  Future<LocationReadResult> getCurrentLocation({
    bool requestPermission = true,
  }) async {
    DevicePermissionStatus permission;
    try {
      permission = await permissionService.check(DevicePermissionType.location);
      if (permission == DevicePermissionStatus.denied && requestPermission) {
        permission = await permissionService.request(
          DevicePermissionType.location,
        );
      }
    } on PermissionServiceException catch (error, stackTrace) {
      debugPrint('Permission service failure: $error\n$stackTrace');
      return const LocationReadResult.failure(
        status: LocationReadStatus.deviceError,
        message: 'Location permission could not be checked.',
      );
    }

    switch (permission) {
      case DevicePermissionStatus.granted:
        break;
      case DevicePermissionStatus.permanentlyDenied:
        return const LocationReadResult.failure(
          status: LocationReadStatus.permissionPermanentlyDenied,
          message:
              'Location permission is permanently denied. Enable it in app settings.',
        );
      case DevicePermissionStatus.restricted:
      case DevicePermissionStatus.denied:
        return const LocationReadResult.failure(
          status: LocationReadStatus.permissionDenied,
          message: 'Location permission is required to obtain GPS coordinates.',
        );
      case DevicePermissionStatus.unknown:
        return const LocationReadResult.failure(
          status: LocationReadStatus.permissionDenied,
          message: 'Location permission status is unavailable.',
        );
    }

    final availability = await gateway.checkGpsAvailability();
    switch (availability) {
      case GpsAvailability.available:
        break;
      case GpsAvailability.serviceDisabled:
        return const LocationReadResult.failure(
          status: LocationReadStatus.locationServicesDisabled,
          message: 'Location services are disabled. Enable GPS to continue.',
        );
      case GpsAvailability.unavailable:
        return const LocationReadResult.failure(
          status: LocationReadStatus.gpsUnavailable,
          message: 'GPS is unavailable on this device.',
        );
      case GpsAvailability.error:
        return const LocationReadResult.failure(
          status: LocationReadStatus.deviceError,
          message: 'GPS status could not be read.',
        );
    }

    try {
      final coordinates = await gateway.getCurrentCoordinates();
      if (!isValidCoordinates(coordinates)) {
        return const LocationReadResult.failure(
          status: LocationReadStatus.invalidCoordinates,
          message: 'The GPS coordinates are invalid.',
        );
      }
      return LocationReadResult.success(coordinates!);
    } on LocationServiceException catch (error) {
      return LocationReadResult.failure(
        status: LocationReadStatus.deviceError,
        message: error.message,
      );
    }
  }

  bool validateCoordinates(Coordinates? coordinates) {
    return isValidCoordinates(coordinates);
  }
}

class LocationServiceException implements Exception {
  const LocationServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
