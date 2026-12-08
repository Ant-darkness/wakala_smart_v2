import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  static const String _channelId = 'wakala_smart_general';
  static const String _channelName = 'WAKALA SMART Notifications';
  static const String _channelDescription =
      'Notifications za shughuli za WAKALA SMART.';

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    await _plugin.initialize(settings: initializationSettings);

    _isInitialized = true;
  }

  Future<bool> requestPermission() async {
    await initialize();

    var granted = true;

    final androidImplementation = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidImplementation != null) {
      final androidGranted = await androidImplementation
          .requestNotificationsPermission();

      granted = androidGranted ?? false;
    }

    final iosImplementation = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();

    if (iosImplementation != null) {
      final iosGranted = await iosImplementation.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );

      granted = iosGranted ?? false;
    }

    return granted;
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    await initialize();

    if (title.trim().isEmpty || body.trim().isEmpty) {
      throw ArgumentError('Notification title and body are required.');
    }

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload,
    );
  }

  Future<void> showSyncSuccess({required int syncedRecords}) async {
    await showNotification(
      id: 1001,
      title: 'Usawazishaji umekamilika',
      body: 'Taarifa $syncedRecords zimesawazishwa kikamilifu.',
      payload: 'sync_success',
    );
  }

  Future<void> showSyncFailure({required String message}) async {
    await showNotification(
      id: 1002,
      title: 'Usawazishaji umeshindwa',
      body: message,
      payload: 'sync_failure',
    );
  }

  Future<void> showDebtReminder({
    required String debtorName,
    required String amount,
  }) async {
    await showNotification(
      id: 1003,
      title: 'Kumbusho la deni',
      body: 'Mkumbushe $debtorName kuhusu deni la $amount.',
      payload: 'debt_reminder',
    );
  }

  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id: id);
  }

  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
  }
}
