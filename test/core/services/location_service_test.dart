import 'package:bhabin_radar/core/permissions/device_permission_service.dart';
import 'package:bhabin_radar/core/services/location_service.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeLocationGateway implements LocationGateway {
  FakeLocationGateway({
    this.availability = GpsAvailability.available,
    this.coordinates = const Coordinates(latitude: -8.65, longitude: 115.21),
  });

  GpsAvailability availability;
  Coordinates? coordinates;

  @override
  Future<GpsAvailability> checkGpsAvailability() async => availability;

  @override
  Future<Coordinates?> getCurrentCoordinates() async => coordinates;
}

class FakePermissionGateway implements PermissionGateway {
  FakePermissionGateway(this.status);

  DevicePermissionStatus status;

  @override
  Future<DevicePermissionStatus> checkPermission(
    DevicePermissionType type,
  ) async => status;

  @override
  Future<DevicePermissionStatus> requestPermission(
    DevicePermissionType type,
  ) async => status;
}

void main() {
  test('accepts coordinates within PRD ranges', () {
    final service = LocationService(
      gateway: FakeLocationGateway(),
      permissionService: DevicePermissionService(
        gateway: FakePermissionGateway(DevicePermissionStatus.granted),
      ),
    );

    expect(
      service.validateCoordinates(
        const Coordinates(latitude: -90, longitude: 180),
      ),
      isTrue,
    );
  });

  test('rejects out-of-range and 0,0 coordinates', () {
    final service = LocationService(gateway: FakeLocationGateway());

    expect(
      service.validateCoordinates(
        const Coordinates(latitude: -90.1, longitude: 0),
      ),
      isFalse,
    );
    expect(
      service.validateCoordinates(const Coordinates(latitude: 0, longitude: 0)),
      isFalse,
    );
  });

  test('denied location permission has explicit result', () async {
    final service = LocationService(
      gateway: FakeLocationGateway(),
      permissionService: DevicePermissionService(
        gateway: FakePermissionGateway(DevicePermissionStatus.denied),
      ),
    );

    final result = await service.getCurrentLocation(requestPermission: false);

    expect(result.status, LocationReadStatus.permissionDenied);
    expect(result.coordinates, isNull);
  });

  test('permanently denied location permission is explicit', () async {
    final service = LocationService(
      gateway: FakeLocationGateway(),
      permissionService: DevicePermissionService(
        gateway: FakePermissionGateway(
          DevicePermissionStatus.permanentlyDenied,
        ),
      ),
    );

    final result = await service.getCurrentLocation();

    expect(result.status, LocationReadStatus.permissionPermanentlyDenied);
  });

  test('disabled GPS is explicit and blocks coordinates', () async {
    final service = LocationService(
      gateway: FakeLocationGateway(
        availability: GpsAvailability.serviceDisabled,
      ),
      permissionService: DevicePermissionService(
        gateway: FakePermissionGateway(DevicePermissionStatus.granted),
      ),
    );

    final result = await service.getCurrentLocation();

    expect(result.status, LocationReadStatus.locationServicesDisabled);
    expect(result.coordinates, isNull);
  });

  test('valid one-shot GPS result is returned', () async {
    final service = LocationService(
      gateway: FakeLocationGateway(),
      permissionService: DevicePermissionService(
        gateway: FakePermissionGateway(DevicePermissionStatus.granted),
      ),
    );

    final result = await service.getCurrentLocation();

    expect(result.status, LocationReadStatus.success);
    expect(result.coordinates?.latitude, -8.65);
  });

  test('zero coordinate from GPS is rejected', () async {
    final service = LocationService(
      gateway: FakeLocationGateway(
        coordinates: const Coordinates(latitude: 0, longitude: 0),
      ),
      permissionService: DevicePermissionService(
        gateway: FakePermissionGateway(DevicePermissionStatus.granted),
      ),
    );

    final result = await service.getCurrentLocation();

    expect(result.status, LocationReadStatus.invalidCoordinates);
  });
}
