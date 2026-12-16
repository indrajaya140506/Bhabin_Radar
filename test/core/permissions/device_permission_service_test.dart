import 'package:bhabin_radar/core/permissions/device_permission_service.dart';
import 'package:flutter_test/flutter_test.dart';

class FakePermissionGateway implements PermissionGateway {
  FakePermissionGateway({
    this.checked = DevicePermissionStatus.granted,
    this.requested = DevicePermissionStatus.granted,
  });

  DevicePermissionStatus checked;
  DevicePermissionStatus requested;

  @override
  Future<DevicePermissionStatus> checkPermission(
    DevicePermissionType type,
  ) async => checked;

  @override
  Future<DevicePermissionStatus> requestPermission(
    DevicePermissionType type,
  ) async => requested;
}

void main() {
  test('permission service delegates camera permission to gateway', () async {
    final gateway = FakePermissionGateway(
      checked: DevicePermissionStatus.granted,
    );
    final service = DevicePermissionService(gateway: gateway);

    expect(
      await service.check(DevicePermissionType.camera),
      DevicePermissionStatus.granted,
    );
  });

  test('permission service exposes denied status', () async {
    final gateway = FakePermissionGateway(
      requested: DevicePermissionStatus.denied,
    );
    final service = DevicePermissionService(gateway: gateway);

    expect(
      await service.request(DevicePermissionType.location),
      DevicePermissionStatus.denied,
    );
  });

  test('permission service exposes permanently denied status', () async {
    final gateway = FakePermissionGateway(
      requested: DevicePermissionStatus.permanentlyDenied,
    );
    final service = DevicePermissionService(gateway: gateway);

    expect(
      await service.request(DevicePermissionType.location),
      DevicePermissionStatus.permanentlyDenied,
    );
  });
}
