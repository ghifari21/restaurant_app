import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_app/data/api/api_services.dart';
import 'package:restaurant_app/data/models/restaurant.dart';
import 'package:restaurant_app/providers/detail/add_review_provider.dart';
import 'package:restaurant_app/providers/detail/restaurant_detail_provider.dart';
import 'package:restaurant_app/providers/detail/review_form_validation_provider.dart';
import 'package:restaurant_app/static/constant.dart';
import 'package:restaurant_app/static/result_state.dart';
import 'package:restaurant_app/ui/widgets/add_review_form_widget.dart';
import 'package:restaurant_app/ui/widgets/error_state_widget.dart';
import 'package:restaurant_app/ui/widgets/favorite_icon_widget.dart';
import 'package:restaurant_app/ui/widgets/list_view_section_widget.dart';
import 'package:restaurant_app/ui/widgets/loading_state_widget.dart';
import 'package:restaurant_app/ui/widgets/user_review_card_widget.dart';

class DetailScreen extends StatefulWidget {
  final String restaurantId;

  const DetailScreen({super.key, required this.restaurantId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<RestaurantDetailProvider>().fetchRestaurantDetail(
        widget.restaurantId,
      );
    });
  }

  void _showAddReviewSheet() async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => ReviewFormValidationProvider(),
            ),
            ChangeNotifierProvider(
              create: (context) =>
                  AddReviewProvider(context.read<ApiServices>()),
            ),
          ],
          child: AddReviewForm(restaurantId: widget.restaurantId),
        );
      },
    );

    // Refresh restaurant detail if review was successfully added
    if (result == true && context.mounted) {
      // Delay to allow data to be processed
      Future.delayed(const Duration(milliseconds: 500), () {
        context.read<RestaurantDetailProvider>().fetchRestaurantDetail(
          widget.restaurantId,
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Review submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<RestaurantDetailProvider>(
        builder: (context, value, _) {
          return switch (value.resultState) {
            // Loading
            RestaurantLoadingState() => LoadingState(),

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

              return ErrorState(
                onRetry: () {
                  context
                      .read<RestaurantDetailProvider>()
                      .fetchRestaurantDetail(widget.restaurantId);
                },
              );
            }(),

            // Loaded
            RestaurantLoadedState<Restaurant>(data: var restaurant) =>
              CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 250.0,
                    pinned: true,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    leading: BackButton(
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                    flexibleSpace: FlexibleSpaceBar(
                      title: Text(
                        restaurant.name,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                      titlePadding: const EdgeInsets.only(left: 48, bottom: 16),
                      background: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Image with Hero animation
                          Hero(
                            tag: restaurant.id,
                            child: Image.network(
                              IMAGE_LARGE + restaurant.pictureId,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const Icon(Icons.broken_image, size: 100),
                            ),
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: [0.0, 0.5, 1.0],
                                colors: [
                                  Theme.of(context).colorScheme.onSurface,
                                  Colors.transparent,
                                  Theme.of(context).colorScheme.onSurface,
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    actions: [FavoriteIcon(restaurant: restaurant)],
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Address
                          Row(
                            children: [
                              const Icon(
                                Icons.pin_drop,
                                size: 18,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${restaurant.address}, ${restaurant.city}',
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Rating
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                size: 18,
                                color: Colors.amber,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                restaurant.rating.toString(),
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Categories
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 4.0,
                            children:
                                restaurant.categories?.map((category) {
                                  return Chip(
                                    label: Text(category.name),
                                    backgroundColor: Theme.of(
                                      context,
                                    ).colorScheme.secondaryContainer,
                                    labelStyle: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSecondaryContainer,
                                    ),
                                  );
                                }).toList() ??
                                [],
                          ),
                          const SizedBox(height: 24),

                          // Description
                          Text(
                            'Description',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Divider(height: 20),
                          Text(
                            restaurant.description,
                            textAlign: TextAlign.justify,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 24),

                          // Foods
                          Text(
                            'Foods',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Divider(height: 20),
                          ListViewSection(
                            items:
                                restaurant.menus?.foods.map((category) {
                                  return category.name;
                                }).toList() ??
                                [],
                            icon: Icons.fastfood,
                          ),
                          const SizedBox(height: 24),

                          // Drinks
                          Text(
                            'Drinks',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Divider(height: 20),
                          ListViewSection(
                            items:
                                restaurant.menus?.drinks.map((category) {
                                  return category.name;
                                }).toList() ??
                                [],
                            icon: Icons.local_bar,
                          ),
                        ],
                      ),
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reviews',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Divider(height: 20),
                          // Button to add review
                          ElevatedButton.icon(
                            icon: const Icon(Icons.edit),
                            label: const Text('Write a Review'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 44),
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.primaryContainer,
                            ),
                            onPressed: () {
                              _showAddReviewSheet();
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Customer Reviews
                  if (restaurant.customerReviews != null &&
                      restaurant.customerReviews!.isNotEmpty)
                    SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final review = restaurant.customerReviews![index];
                        return UserReviewCard(review: review);
                      }, childCount: restaurant.customerReviews!.length),
                    )
                  else
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Center(
                          child: Text(
                            'No reviews yet.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            _ => SizedBox.shrink(),
          };
        },
      ),
    );
  }
}
