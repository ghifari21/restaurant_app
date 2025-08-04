import 'package:flutter/material.dart';

class FavoriteAppBarProvider extends ChangeNotifier {
  Color _appBarColor = Colors.transparent;
  bool _showClearButton = false;

  Color get appBarColor => _appBarColor;

  bool get showClearButton => _showClearButton;

  void updateAppBarColor(double offset, Color primaryColor) {
    Color newColor;
    if (offset > 100) {
      newColor = primaryColor;
    } else {
      newColor = Colors.transparent;
    }

    if (_appBarColor != newColor) {
      _appBarColor = newColor;
      notifyListeners();
    }
  }

  void updateClearButtonVisibility(String text) {
    if (text.isNotEmpty != _showClearButton) {
      _showClearButton = text.isNotEmpty;
      notifyListeners();
    }
  }
}
