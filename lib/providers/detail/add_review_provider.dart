import 'package:flutter/widgets.dart';
import 'package:restaurant_app/data/api/api_services.dart';
import 'package:restaurant_app/static/result_state.dart';

class AddReviewProvider extends ChangeNotifier {
  final ApiServices _apiServices;

  AddReviewProvider(this._apiServices);

  ResultState _resultState = RestaurantNoneState();

  ResultState get resultState => _resultState;

  Future<bool> addReview(
    String restaurantId,
    String name,
    String review,
  ) async {
    try {
      _resultState = RestaurantLoadingState();
      notifyListeners();

      final result = await _apiServices.addReview(restaurantId, name, review);

      if (result.error) {
        _resultState = RestaurantErrorState(result.message);
        notifyListeners();
        return false;
      } else {
        _resultState = RestaurantLoadedState(true);
        notifyListeners();
        return true;
      }
    } on Exception catch (e) {
      _resultState = RestaurantErrorState(e.toString());
      notifyListeners();
      return false;
    }
  }
}
