import 'package:flutter/widgets.dart';

class ReviewFormValidationProvider extends ChangeNotifier {
  String? _nameErrorText;
  String? _reviewErrorText;

  String? get nameErrorText => _nameErrorText;

  String? get reviewErrorText => _reviewErrorText;

  bool validateForm(String name, String review) {
    bool isFormValid = true;

    if (name.isEmpty) {
      _nameErrorText = 'Name cannot be empty';
      isFormValid = false;
    } else {
      _nameErrorText = null;
    }

    if (review.isEmpty) {
      _reviewErrorText = 'Review cannot be empty';
      isFormValid = false;
    } else {
      _reviewErrorText = null;
    }

    notifyListeners();

    return isFormValid;
  }
}
