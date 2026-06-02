import 'package:equatable/equatable.dart';

import 'address.dart';
import 'payment_method.dart';

enum OrderStatus { confirmed, preparing, onTheWay, delivered, cancelled }

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
        OrderStatus.confirmed => 'Order Confirmed',
        OrderStatus.preparing => 'Preparing',
        OrderStatus.onTheWay => 'On the Way',
        OrderStatus.delivered => 'Delivered',
        OrderStatus.cancelled => 'Cancelled',
      };

  String get description => switch (this) {
        OrderStatus.confirmed => 'Your order has been confirmed!',
        OrderStatus.preparing => 'The restaurant is preparing your food',
        OrderStatus.onTheWay => 'Your delivery partner is on the way',
        OrderStatus.delivered => 'Your order has been delivered. Enjoy!',
        OrderStatus.cancelled => 'Your order was cancelled',
      };
}

class OrderItem extends Equatable {
  final String name;
  final double price;
  final int quantity;

  const OrderItem({
    required this.name,
    required this.price,
    required this.quantity,
  });

  double get lineTotal => price * quantity;

  @override
  List<Object?> get props => [name, price, quantity];
}

class Order extends Equatable {
  final String id;
  final String restaurantName;
  final List<OrderItem> items;
  final DeliveryAddress address;
  final PaymentMethod paymentMethod;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final OrderStatus status;
  final DateTime createdAt;

  const Order({
    required this.id,
    required this.restaurantName,
    required this.items,
    required this.address,
    required this.paymentMethod,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  Order copyWith({OrderStatus? status}) => Order(
        id: id,
        restaurantName: restaurantName,
        items: items,
        address: address,
        paymentMethod: paymentMethod,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        total: total,
        status: status ?? this.status,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props =>
      [id, status, items, address, paymentMethod, subtotal, deliveryFee, total, createdAt];
}
