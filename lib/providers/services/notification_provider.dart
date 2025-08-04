import 'package:flutter/widgets.dart';
import 'package:restaurant_app/services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationService notificationService;
  bool? _permission = false;

  NotificationProvider(this.notificationService);

  bool? get permission => _permission;

  Future<void> requestPermissions() async {
    _permission = await notificationService.requestPermissions();
    notifyListeners();
  }

  void scheduleDailyElevenAMNotification() {
    notificationService.scheduleDailyElevenAMNotification();
  }

  Future<void> cancelNotification() async {
    await notificationService.cancelNotification();
  }
}
