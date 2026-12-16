import 'package:flutter/services.dart';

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

class MethodChannelPermissionGateway implements PermissionGateway {
  MethodChannelPermissionGateway({MethodChannel? channel})
    : channel =
          channel ?? const MethodChannel('bhabin_radar/device_permission');

  final MethodChannel channel;

  @override
  Future<DevicePermissionStatus> checkPermission(
    DevicePermissionType type,
  ) async {
    try {
      final result = await channel.invokeMethod<Object?>('checkPermission', {
        'permission': type.name,
      });
      return _parseStatus(result?.toString());
    } on MissingPluginException {
      throw PermissionServiceException(
        'Permission handler is not available on this device.',
      );
    } on PlatformException catch (error) {
      throw PermissionServiceException(
        error.message ?? 'Permission could not be checked.',
      );
    }
  }

  @override
  Future<DevicePermissionStatus> requestPermission(
    DevicePermissionType type,
  ) async {
    try {
      final result = await channel.invokeMethod<Object?>('requestPermission', {
        'permission': type.name,
      });
      return _parseStatus(result?.toString());
    } on MissingPluginException {
      throw PermissionServiceException(
        'Permission handler is not available on this device.',
      );
    } on PlatformException catch (error) {
      throw PermissionServiceException(
        error.message ?? 'Permission could not be requested.',
      );
    }
  }

  DevicePermissionStatus _parseStatus(String? status) {
    switch (status) {
      case 'granted':
        return DevicePermissionStatus.granted;
      case 'denied':
        return DevicePermissionStatus.denied;
      case 'permanentlyDenied':
        return DevicePermissionStatus.permanentlyDenied;
      case 'restricted':
        return DevicePermissionStatus.restricted;
      default:
        return DevicePermissionStatus.unknown;
    }
  }
}

class DevicePermissionService {
  DevicePermissionService({PermissionGateway? gateway})
    : gateway = gateway ?? MethodChannelPermissionGateway();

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
