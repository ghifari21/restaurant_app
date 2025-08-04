import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_app/data/models/restaurant.dart';
import 'package:restaurant_app/providers/services/local_database_provider.dart';

class FavoriteIcon extends StatelessWidget {
  final Restaurant restaurant;

  const FavoriteIcon({super.key, required this.restaurant});

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.watch<LocalDatabaseProvider>().isFavorite(
      restaurant.id,
    );

    return IconButton(
      onPressed: () async {
        final provider = context.read<LocalDatabaseProvider>();
        if (isFavorite) {
          await provider.removeRestaurant(restaurant.id);
        } else {
          await provider.addRestaurant(restaurant.toEntity());
        }
        await provider.loadFavoriteRestaurants();
      },
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: Colors.pink,
      ),
    );
  }
}
