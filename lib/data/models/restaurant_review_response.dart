import 'dart:convert';

import 'package:restaurant_app/data/models/customer_review.dart';

class RestaurantReviewResponse {
  bool error;
  String message;
  List<CustomerReview> customerReviews;

  RestaurantReviewResponse({
    required this.error,
    required this.message,
    required this.customerReviews,
  });

  factory RestaurantReviewResponse.fromRawJson(String str) =>
      RestaurantReviewResponse.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory RestaurantReviewResponse.fromJson(Map<String, dynamic> json) {
    return RestaurantReviewResponse(
      error: json["error"],
      message: json["message"],
      customerReviews: List<CustomerReview>.from(
        json["customerReviews"].map((x) => CustomerReview.fromJson(x)),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    "error": error,
    "message": message,
    "customerReviews": List<dynamic>.from(
      customerReviews.map((x) => x.toJson()),
    ),
  };
}
