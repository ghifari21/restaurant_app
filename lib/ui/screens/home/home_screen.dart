import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_app/data/models/restaurant.dart';
import 'package:restaurant_app/providers/home/home_app_bar_provider.dart';
import 'package:restaurant_app/providers/home/restaurant_list_provider.dart';
import 'package:restaurant_app/providers/services/local_database_provider.dart';
import 'package:restaurant_app/static/navigation_route.dart';
import 'package:restaurant_app/static/result_state.dart';
import 'package:restaurant_app/ui/widgets/error_state_widget.dart';
import 'package:restaurant_app/ui/widgets/loading_state_widget.dart';
import 'package:restaurant_app/ui/widgets/restaurant_card_widget.dart';
import 'package:restaurant_app/ui/widgets/sliver_search_app_bar_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
    _searchController.addListener(_searchListener);
    Future.microtask(() {
      context.read<RestaurantListProvider>().fetchRestaurantList();
    });
  }

  void _scrollListener() {
    context.read<HomeAppBarProvider>().updateAppBarColor(
      _scrollController.offset,
      Theme.of(context).colorScheme.primary,
    );
  }

  void _searchListener() {
    context.read<HomeAppBarProvider>().updateClearButtonVisibility(
      _searchController.text,
    );
  }

  void _searchRestaurants(String query) {
    if (query.isNotEmpty) {
      Navigator.pushNamed(
        context,
        NavigationRoute.searchRoute.name,
        arguments: query,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a search query.'),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _searchController.removeListener(_searchListener);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appBarColor = context.watch<HomeAppBarProvider>().appBarColor;

    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          Consumer<HomeAppBarProvider>(
            builder: (context, provider, _) {
              return SliverSearchAppBar(
                searchController: _searchController,
                onSubmitted: _searchRestaurants,
                onClear: () => _searchController.clear(),
                appBarColor: appBarColor,
                isShowClearButton: provider.showClearButton,
                toSetting: () {
                  Navigator.pushNamed(
                    context,
                    NavigationRoute.settingRoute.name,
                  );
                },
              );
            },
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 24.0, 16.0, 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Restaurant',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Recommendation restaurant for you!',
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          Consumer2<RestaurantListProvider, LocalDatabaseProvider>(
            builder:
                (context, restaurantListProvider, localDatabaseProvider, _) {
                  return switch (restaurantListProvider.resultState) {
                    // Loading
                    RestaurantLoadingState() => SliverFillRemaining(
                      hasScrollBody: false,
                      child: LoadingState(),
                    ),

                    // Error
                    RestaurantErrorState(error: var message) => () {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        ScaffoldMessenger.of(context).removeCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(message),
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.error,
                          ),
                        );
                      });

                      return SliverFillRemaining(
                        hasScrollBody: false,
                        child: ErrorState(
                          onRetry: () {
                            context
                                .read<RestaurantListProvider>()
                                .fetchRestaurantList();
                          },
                        ),
                      );
                    }(),

                    // Loaded
                    RestaurantLoadedState<List<Restaurant>>(
                      data: var restaurantList,
                    ) =>
                      SliverPadding(
                        padding: const EdgeInsets.all(16.0),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 16,
                                childAspectRatio: 0.75,
                              ),
                          delegate: SliverChildBuilderDelegate((
                            BuildContext context,
                            int index,
                          ) {
                            return RestaurantCard(
                              restaurant: restaurantList[index],
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  NavigationRoute.detailRoute.name,
                                  arguments: restaurantList[index].id,
                                );
                              },
                            );
                          }, childCount: restaurantList.length),
                        ),
                      ),

                    _ => const SliverToBoxAdapter(child: SizedBox.shrink()),
                  };
                },
          ),
        ],
      ),
    );
  }
}
