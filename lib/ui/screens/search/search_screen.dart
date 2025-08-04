import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_app/data/models/restaurant.dart';
import 'package:restaurant_app/providers/search/restaurant_search_provider.dart';
import 'package:restaurant_app/providers/search/search_app_bar_provider.dart';
import 'package:restaurant_app/static/navigation_route.dart';
import 'package:restaurant_app/static/result_state.dart';
import 'package:restaurant_app/ui/widgets/error_state_widget.dart';
import 'package:restaurant_app/ui/widgets/loading_state_widget.dart';
import 'package:restaurant_app/ui/widgets/restaurant_card_widget.dart';
import 'package:restaurant_app/ui/widgets/sliver_search_app_bar_widget.dart';

class SearchScreen extends StatefulWidget {
  final String query;

  const SearchScreen({super.key, required this.query});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.query;
    _scrollController.addListener(_scrollListener);
    _searchController.addListener(_searchListener);
    Future.microtask(() {
      context.read<RestaurantSearchProvider>().searchRestaurant(widget.query);
    });
  }

  void _scrollListener() {
    context.read<SearchAppBarProvider>().updateAppBarColor(
      _scrollController.offset,
      Theme.of(context).colorScheme.primary,
    );
  }

  void _searchListener() {
    context.read<SearchAppBarProvider>().updateClearButtonVisibility(
      _searchController.text,
    );
  }

  void _searchRestaurants(String query) {
    if (query.isNotEmpty) {
      context.read<RestaurantSearchProvider>().searchRestaurant(query);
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
    final appBarColor = context.watch<SearchAppBarProvider>().appBarColor;

    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          Consumer<SearchAppBarProvider>(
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

          Consumer<RestaurantSearchProvider>(
            builder: (context, value, child) {
              return switch (value.resultState) {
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
                        backgroundColor: Theme.of(context).colorScheme.error,
                      ),
                    );
                  });

                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorState(
                      onRetry: () {
                        _searchRestaurants(_searchController.text);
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
                    sliver: SliverMainAxisGroup(
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Text(
                              'Showing ${restaurantList.length} results for "${_searchController.text}"',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ),
                        ),
                        SliverGrid(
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
                      ],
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
