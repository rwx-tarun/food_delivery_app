import '../models/menu_item.dart';
import '../models/restaurant.dart';

/// Abstraction over the catalog source. Swap for a REST/GraphQL client later.
abstract class RestaurantRepository {
  Future<List<Restaurant>> fetchRestaurants();
  Future<Restaurant> fetchRestaurant(String id);
  List<String> get categories;
}

class MockRestaurantRepository implements RestaurantRepository {
  @override
  List<String> get categories =>
      ['All', 'Burgers', 'Pizza', 'Sushi', 'Healthy', 'Dessert', 'Drinks'];

  @override
  Future<List<Restaurant>> fetchRestaurants() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return _seed;
  }

  @override
  Future<Restaurant> fetchRestaurant(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return _seed.firstWhere((r) => r.id == id);
  }

  static const _img =
      'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=600';

  static final List<Restaurant> _seed = [
    Restaurant(
      id: 'r1',
      name: 'The Burger Joint',
      cuisine: 'American • Burgers',
      imageUrl:
          'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=600',
      rating: 4.7,
      deliveryMinutes: 25,
      deliveryFee: 1.99,
      categories: ['Burgers'],
      menu: const [
        MenuItem(
          id: 'm1',
          name: 'Classic Cheeseburger',
          description: 'Beef patty, cheddar, lettuce, house sauce',
          price: 8.50,
          imageUrl:
              'https://images.unsplash.com/photo-1550547660-d9450f859349?w=400',
        ),
        MenuItem(
          id: 'm2',
          name: 'Double Bacon Stack',
          description: 'Two patties, crispy bacon, smoked cheese',
          price: 11.90,
          imageUrl:
              'https://images.unsplash.com/photo-1553979459-d2229ba7433b?w=400',
        ),
        MenuItem(
          id: 'm3',
          name: 'Garden Veggie Burger',
          description: 'Chickpea patty, avocado, greens',
          price: 9.20,
          imageUrl:
              'https://images.unsplash.com/photo-1525059696034-4967a8e1dca2?w=400',
          isVeg: true,
        ),
      ],
    ),
    Restaurant(
      id: 'r2',
      name: 'Napoli Wood-Fired',
      cuisine: 'Italian • Pizza',
      imageUrl:
          'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=600',
      rating: 4.8,
      deliveryMinutes: 35,
      deliveryFee: 2.49,
      categories: ['Pizza'],
      menu: const [
        MenuItem(
          id: 'm4',
          name: 'Margherita',
          description: 'San Marzano tomato, fior di latte, basil',
          price: 12.00,
          imageUrl:
              'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=400',
          isVeg: true,
        ),
        MenuItem(
          id: 'm5',
          name: 'Diavola',
          description: 'Spicy salami, chilli, mozzarella',
          price: 14.50,
          imageUrl:
              'https://images.unsplash.com/photo-1628840042765-356cda07504e?w=400',
        ),
      ],
    ),
    Restaurant(
      id: 'r3',
      name: 'Sakura Sushi',
      cuisine: 'Japanese • Sushi',
      imageUrl:
          'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?w=600',
      rating: 4.6,
      deliveryMinutes: 40,
      deliveryFee: 3.00,
      categories: ['Sushi'],
      menu: const [
        MenuItem(
          id: 'm6',
          name: 'Salmon Nigiri (6 pcs)',
          description: 'Fresh salmon over seasoned rice',
          price: 10.00,
          imageUrl:
              'https://images.unsplash.com/photo-1583623025817-d180a2221d0a?w=400',
        ),
        MenuItem(
          id: 'm7',
          name: 'Dragon Roll',
          description: 'Eel, cucumber, avocado, tobiko',
          price: 13.75,
          imageUrl:
              'https://images.unsplash.com/photo-1617196034796-73dfa7b1fd56?w=400',
        ),
      ],
    ),
    Restaurant(
      id: 'r4',
      name: 'Green Bowl',
      cuisine: 'Healthy • Bowls',
      imageUrl: _img,
      rating: 4.5,
      deliveryMinutes: 20,
      deliveryFee: 1.50,
      categories: ['Healthy'],
      menu: const [
        MenuItem(
          id: 'm8',
          name: 'Quinoa Power Bowl',
          description: 'Quinoa, roasted veg, tahini',
          price: 9.90,
          imageUrl:
              'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400',
          isVeg: true,
        ),
      ],
    ),
  ];
}
