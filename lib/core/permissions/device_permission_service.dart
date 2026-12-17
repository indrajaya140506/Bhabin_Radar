import 'package:geolocator/geolocator.dart';

enum DevicePermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  restricted,
  unknown,
}

enum DevicePermissionType { camera, location }

abstract class PermissionGateway {
  Future<DevicePermissionStatus> checkPermission(DevicePermissionType type);

  Future<DevicePermissionStatus> requestPermission(DevicePermissionType type);
}

class GeolocatorPermissionGateway implements PermissionGateway {
  const GeolocatorPermissionGateway();

  @override
  Future<DevicePermissionStatus> checkPermission(
    DevicePermissionType type,
  ) async {
    if (type != DevicePermissionType.location) {
      throw const PermissionServiceException(
        'Camera permission is handled by the image picker.',
      );
    }
    try {
      return _map(await Geolocator.checkPermission());
    } on Exception {
      throw const PermissionServiceException(
        'Location permission could not be checked.',
      );
    }
  }

  @override
  Future<DevicePermissionStatus> requestPermission(
    DevicePermissionType type,
  ) async {
    if (type != DevicePermissionType.location) {
      throw const PermissionServiceException(
        'Camera permission is handled by the image picker.',
      );
    }
    try {
      return _map(await Geolocator.requestPermission());
    } on Exception {
      throw const PermissionServiceException(
        'Location permission could not be requested.',
      );
    }
  }

  DevicePermissionStatus _map(LocationPermission permission) {
    switch (permission) {
      case LocationPermission.whileInUse:
      case LocationPermission.always:
        return DevicePermissionStatus.granted;
      case LocationPermission.denied:
        return DevicePermissionStatus.denied;
      case LocationPermission.deniedForever:
        return DevicePermissionStatus.permanentlyDenied;
      case LocationPermission.unableToDetermine:
        return DevicePermissionStatus.unknown;
    }
  }
}

class DevicePermissionService {
  DevicePermissionService({PermissionGateway? gateway})
    : gateway = gateway ?? const GeolocatorPermissionGateway();

  final PermissionGateway gateway;

  Future<DevicePermissionStatus> check(DevicePermissionType type) {
    return gateway.checkPermission(type);
  }

  Future<DevicePermissionStatus> request(DevicePermissionType type) {
    return gateway.requestPermission(type);
  }
}

class PermissionServiceException implements Exception {
  const PermissionServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
