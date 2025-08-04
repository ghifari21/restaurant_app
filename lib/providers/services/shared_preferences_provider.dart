import 'package:flutter/widgets.dart';
import 'package:restaurant_app/services/shared_preferences_service.dart';

class SharedPreferencesProvider extends ChangeNotifier {
  final SharedPreferencesService _service;
  String _message = '';
  bool _isDarkMode = false;
  bool _isReminderEnabled = false;

  SharedPreferencesProvider(this._service) {
    getThemeSetting();
    getReminderSetting();
  }

  String get message => _message;

  bool get isDarkMode => _isDarkMode;

  bool get isReminderEnabled => _isReminderEnabled;

  Future<void> saveThemeSetting(bool isDarkMode) async {
    try {
      await _service.saveThemeSetting(isDarkMode);
      _isDarkMode = isDarkMode;
      _message = "Your theme setting is saved";
    } catch (e) {
      _message = "Failed to save your theme setting";
    }
    notifyListeners();
  }

  Future<void> saveReminderSetting(bool isReminderEnabled) async {
    try {
      await _service.saveReminderSetting(isReminderEnabled);
      _isReminderEnabled = isReminderEnabled;
      _message = "Your reminder setting is saved";
    } catch (e) {
      _message = "Failed to save your reminder setting";
    }
    notifyListeners();
  }

  void getThemeSetting() {
    try {
      _isDarkMode = _service.getThemeSetting();
      _message = "Theme setting successfully retrieved";
    } catch (e) {
      _message = "Failed to get your theme setting";
    }
    notifyListeners();
  }

  void getReminderSetting() {
    try {
      _isReminderEnabled = _service.getReminderSetting();
      _message = "Reminder setting successfully retrieved";
    } catch (e) {
      _message = "Failed to get your reminder setting";
    }
    notifyListeners();
  }
}
