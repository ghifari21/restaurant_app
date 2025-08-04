sealed class ResultState {}

class RestaurantNoneState extends ResultState {}

class RestaurantLoadingState extends ResultState {}

class RestaurantErrorState extends ResultState {
  final String error;

  RestaurantErrorState(this.error);
}

class RestaurantLoadedState<T> extends ResultState {
  final T data;

  RestaurantLoadedState(this.data);
}
