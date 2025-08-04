import 'package:flutter/widgets.dart';
import 'package:restaurant_app/data/api/api_services.dart';
import 'package:restaurant_app/static/result_state.dart';

class RestaurantSearchProvider extends ChangeNotifier {
  final ApiServices _apiServices;

  RestaurantSearchProvider(this._apiServices);

  ResultState _resultState = RestaurantNoneState();

  ResultState get resultState => _resultState;

  Future<void> searchRestaurant(String query) async {
    try {
      _resultState = RestaurantLoadingState();
      notifyListeners();
      final result = await _apiServices.searchRestaurants(query);
      if (result.error) {
        _resultState = RestaurantErrorState("Something went wrong");
        notifyListeners();
      } else {
        _resultState = RestaurantLoadedState(result.restaurants);
        notifyListeners();
      }
    } on Exception catch (e) {
      _resultState = RestaurantErrorState(e.toString());
    }

    notifyListeners();
  }
}
