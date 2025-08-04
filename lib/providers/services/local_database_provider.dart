import 'package:flutter/widgets.dart';
import 'package:restaurant_app/data/models/restaurant_entity.dart';
import 'package:restaurant_app/services/sqlite_service.dart';
import 'package:restaurant_app/static/result_state.dart';

class LocalDatabaseProvider extends ChangeNotifier {
  final SqliteService _service;
  String _message = '';
  List<RestaurantEntity> _restaurants = [];
  ResultState _resultState = RestaurantNoneState();

  LocalDatabaseProvider(this._service);

  String get getMessage => _message;

  List<RestaurantEntity> get restaurants => _restaurants;

  ResultState get resultState => _resultState;

  Future<void> addRestaurant(RestaurantEntity data) async {
    try {
      final result = await _service.insertItem(data);

      final isError = result == 0;
      if (isError) {
        _message = 'Failed to add favorite restaurant';
        notifyListeners();
      } else {
        _message = 'Successfully added favorite restaurant';
        notifyListeners();
      }
    } catch (e) {
      _message = 'Failed to add favorite restaurant';
      notifyListeners();
    }
  }

  Future<void> loadFavoriteRestaurants() async {
    try {
      _resultState = RestaurantLoadingState();
      notifyListeners();

      final result = await _service.getAllItems();

      if (result.isEmpty) {
        _message = 'No favorite restaurants found';
        _resultState = RestaurantLoadedState<List<RestaurantEntity>>([]);
        _restaurants = [];
        notifyListeners();
      } else {
        _message = 'Successfully loaded favorite restaurants';
        _resultState = RestaurantLoadedState<List<RestaurantEntity>>(result);
        _restaurants = result;
        notifyListeners();
      }
    } catch (e) {
      _message = 'Failed to load favorite restaurants';
      _resultState = RestaurantErrorState(_message);
      notifyListeners();
    }
  }

  Future<void> removeRestaurant(String id) async {
    try {
      await _service.removeItem(id);
      _message = 'Successfully removed favorite restaurant';
      notifyListeners();
    } catch (e) {
      _message = 'Failed to remove favorite restaurant';
      notifyListeners();
    }
  }

  bool isFavorite(String id) {
    return _restaurants.any((restaurant) => restaurant.id == id);
  }
}
