import 'package:equatable/equatable.dart';

import 'menu_item.dart';

class Restaurant extends Equatable {
  final String id;
  final String name;
  final String cuisine;
  final String imageUrl;
  final double rating;
  final int deliveryMinutes;
  final double deliveryFee;
  final List<String> categories;
  final List<MenuItem> menu;

  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.imageUrl,
    required this.rating,
    required this.deliveryMinutes,
    required this.deliveryFee,
    this.categories = const [],
    this.menu = const [],
  });

  @override
  List<Object?> get props =>
      [id, name, cuisine, imageUrl, rating, deliveryMinutes, deliveryFee];
}
