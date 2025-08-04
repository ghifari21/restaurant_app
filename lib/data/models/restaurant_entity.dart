import 'dart:convert';

import 'package:restaurant_app/data/models/restaurant.dart';

class RestaurantEntity {
  String id;
  String name;
  String description;
  String city;
  String pictureId;
  double rating;

  RestaurantEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.city,
    required this.pictureId,
    required this.rating,
  });

  factory RestaurantEntity.fromRawJson(String str) =>
      RestaurantEntity.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory RestaurantEntity.fromJson(Map<String, dynamic> json) =>
      RestaurantEntity(
        id: json["id"],
        name: json["name"],
        description: json["description"],
        city: json["city"],
        pictureId: json["pictureId"],
        rating: json["rating"].toDouble(),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "description": description,
    "city": city,
    "pictureId": pictureId,
    "rating": rating,
  };

  Restaurant toModel() {
    return Restaurant(
      id: id,
      name: name,
      description: description,
      city: city,
      pictureId: pictureId,
      rating: rating,
    );
  }
}
