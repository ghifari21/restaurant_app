import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:restaurant_app/data/api/api_services.dart';
import 'package:restaurant_app/data/models/restaurant.dart';
import 'package:restaurant_app/data/models/restaurant_list_response.dart';
import 'package:restaurant_app/providers/home/restaurant_list_provider.dart';
import 'package:restaurant_app/static/result_state.dart';

class MockApiService extends Mock implements ApiServices {}

void main() {
  late MockApiService apiService;
  late RestaurantListProvider restaurantListProvider;
  final dummyRestaurant = Restaurant(
    id: '1',
    name: 'Dummy Kofisyop',
    description: 'Description for dummy kofisyop',
    pictureId: '1',
    city: 'Test Dummy City',
    rating: 4.5,
  );
  final successResponse = RestaurantListResponse(
    error: false,
    message: 'success',
    count: 1,
    restaurants: [dummyRestaurant],
  );

  setUp(() {
    apiService = MockApiService();
    restaurantListProvider = RestaurantListProvider(apiService);
  });

  group('restaurant list provider', () {
    test('should return RestaurantNoneState when provider initialize.', () {
      expect(restaurantListProvider.resultState, isA<RestaurantNoneState>());
    });

    test(
      'should return RestaurantLoadedState with list of restaurant when success fetching data from API',
      () async {
        when(
          () => apiService.getRestaurantList(),
        ).thenAnswer((_) async => successResponse);

        await restaurantListProvider.fetchRestaurantList();

        expect(
          restaurantListProvider.resultState,
          isA<RestaurantLoadedState<List<Restaurant>>>(),
        );
        final loadedState =
            restaurantListProvider.resultState
                as RestaurantLoadedState<List<Restaurant>>;
        expect(loadedState.data.first.id, dummyRestaurant.id);
      },
    );

    test(
      'should return RestaurantErrorState when failed fetching data from API',
      () async {
        when(
          () => apiService.getRestaurantList(),
        ).thenThrow(Exception('Failed to fetch data'));

        await restaurantListProvider.fetchRestaurantList();

        expect(restaurantListProvider.resultState, isA<RestaurantErrorState>());
        final errorState =
            restaurantListProvider.resultState as RestaurantErrorState;
        expect(errorState.error, isA<String>());
      },
    );
  });
}
