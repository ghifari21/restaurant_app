import 'dart:convert';

import 'package:restaurant_app/data/models/category.dart';
import 'package:restaurant_app/data/models/customer_review.dart';
import 'package:restaurant_app/data/models/menu.dart';
import 'package:restaurant_app/data/models/restaurant_entity.dart';

class Restaurant {
  String id;
  String name;
  String description;
  String city;
  String? address;
  String pictureId;
  List<Category>? categories;
  Menu? menus;
  double? rating;
  List<CustomerReview>? customerReviews;

  Restaurant({
    required this.id,
    required this.name,
    required this.description,
    required this.city,
    required this.pictureId,
    this.address,
    this.categories,
    this.menus,
    this.rating,
    this.customerReviews,
  });

  factory Restaurant.fromRawJson(String str) =>
      Restaurant.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Restaurant.fromJson(Map<String, dynamic> json) => Restaurant(
    id: json["id"],
    name: json["name"],
    description: json["description"],
    city: json["city"],
    pictureId: json["pictureId"],
    address: json["address"],

    categories: json["categories"] == null
        ? []
        : List<Category>.from(
            json["categories"].map((x) => Category.fromJson(x)),
          ),

    menus: json["menus"] == null ? null : Menu.fromJson(json["menus"]),

    rating: json["rating"]?.toDouble(),

    customerReviews: json["customerReviews"] == null
        ? []
        : List<CustomerReview>.from(
            json["customerReviews"].map((x) => CustomerReview.fromJson(x)),
          ),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "description": description,
    "city": city,
    "address": address,
    "pictureId": pictureId,
    "categories": categories == null
        ? []
        : List<dynamic>.from(categories!.map((x) => x.toJson())),
    "menus": menus?.toJson(),
    "rating": rating,
    "customerReviews": customerReviews == null
        ? []
        : List<dynamic>.from(customerReviews!.map((x) => x.toJson())),
  };

  RestaurantEntity toEntity() {
    return RestaurantEntity(
      id: id,
      name: name,
      description: description,
      city: city,
      pictureId: pictureId,
      rating: rating ?? 0.0,
    );
  }
}
