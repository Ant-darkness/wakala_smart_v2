import 'package:permission_handler/permission_handler.dart' as permissions;

class PermissionService {
  Future<bool> get hasCameraPermission async {
    return permissions.Permission.camera.isGranted;
  }

  Future<bool> get hasNotificationPermission async {
    return permissions.Permission.notification.isGranted;
  }

  Future<bool> get hasLocationPermission async {
    return permissions.Permission.locationWhenInUse.isGranted;
  }

  Future<bool> requestCameraPermission() async {
    final status = await permissions.Permission.camera.request();
    return status.isGranted;
  }

  Future<bool> requestNotificationPermission() async {
    final status = await permissions.Permission.notification.request();
    return status.isGranted;
  }

  Future<bool> requestLocationPermission() async {
    final status = await permissions.Permission.locationWhenInUse.request();
    return status.isGranted;
  }

  Future<bool> get isCameraPermanentlyDenied async {
    return permissions.Permission.camera.isPermanentlyDenied;
  }

  Future<bool> get isNotificationPermanentlyDenied async {
    return permissions.Permission.notification.isPermanentlyDenied;
  }

  Future<bool> get isLocationPermanentlyDenied async {
    return permissions.Permission.locationWhenInUse.isPermanentlyDenied;
  }

  Future<bool> openAppSettings() {
    return permissions.openAppSettings();
  }
}
