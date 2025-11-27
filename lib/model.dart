import 'package:hive/hive.dart';

part 'model.g.dart';

class Restaurant {
  final String id;
  final String name;
  final String description;
  final String pictureId;
  final String city;
  final double rating;

  Restaurant({
    required this.id,
    required this.name,
    required this.description,
    required this.pictureId,
    required this.city,
    required this.rating,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      pictureId: json['pictureId'],
      city: json['city'],
      rating: (json['rating'] as num).toDouble(), 
    );
  }
}

class RestaurantDetail {
  final String id;
  final String name;
  final String description;
  final String city;
  final String address;
  final String pictureId;
  final double rating;
  final List<String> categories;
  final List<String> foods;
  final List<String> drinks;

  RestaurantDetail({
    required this.id,
    required this.name,
    required this.description,
    required this.city,
    required this.address,
    required this.pictureId,
    required this.rating,
    required this.categories,
    required this.foods,
    required this.drinks,
  });

  factory RestaurantDetail.fromJson(Map<String, dynamic> json) {
    var restaurant = json['restaurant'];
    return RestaurantDetail(
      id: restaurant['id'],
      name: restaurant['name'],
      description: restaurant['description'],
      city: restaurant['city'],
      address: restaurant['address'],
      pictureId: restaurant['pictureId'],
      rating: (restaurant['rating'] as num).toDouble(),
      categories: (restaurant['categories'] as List).map((e) => e['name'].toString()).toList(),
      foods: (restaurant['menus']['foods'] as List).map((e) => e['name'].toString()).toList(),
      drinks: (restaurant['menus']['drinks'] as List).map((e) => e['name'].toString()).toList(),
    );
  }
}

@HiveType(typeId: 1)
class FavoriteModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String pictureId;

  @HiveField(3)
  final String city;

  @HiveField(4)
  final double rating;

  @HiveField(5)
  final String userId;

  FavoriteModel({
    required this.id,
    required this.name,
    required this.pictureId,
    required this.city,
    required this.rating,
    required this.userId,
  });
}