import 'dart:async';
import 'dart:math';

import '../models/cart_item.dart';
import '../models/address.dart';
import '../models/order.dart';
import '../models/payment_method.dart';

abstract class OrderRepository {
  Future<Order> placeOrder({
    required List<CartItem> cartItems,
    required String restaurantName,
    required DeliveryAddress address,
    required PaymentMethod paymentMethod,
    required double deliveryFee,
  });

  Stream<Order> trackOrder(String orderId);

  Future<List<Order>> getOrderHistory();
}

class MockOrderRepository implements OrderRepository {
  final _orders = <String, Order>{};
  final _controllers = <String, StreamController<Order>>{};
  final _history = <Order>[];

  @override
  Future<Order> placeOrder({
    required List<CartItem> cartItems,
    required String restaurantName,
    required DeliveryAddress address,
    required PaymentMethod paymentMethod,
    required double deliveryFee,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));

    final id = 'ORD-${(10000 + Random().nextInt(89999))}';
    final items = cartItems
        .map((c) => OrderItem(name: c.item.name, price: c.item.price, quantity: c.quantity))
        .toList();
    final subtotal = items.fold<double>(0, (s, i) => s + i.lineTotal);

    final order = Order(
      id: id,
      restaurantName: restaurantName,
      items: items,
      address: address,
      paymentMethod: paymentMethod,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      total: subtotal + deliveryFee,
      status: OrderStatus.confirmed,
      createdAt: DateTime.now(),
    );

    _orders[id] = order;
    _history.insert(0, order);
    _simulateProgression(id);
    return order;
  }

  void _simulateProgression(String id) async {
    final stages = [OrderStatus.preparing, OrderStatus.onTheWay, OrderStatus.delivered];
    for (final stage in stages) {
      await Future<void>.delayed(const Duration(seconds: 8));
      final current = _orders[id];
      if (current == null) break;
      final updated = current.copyWith(status: stage);
      _orders[id] = updated;
      final idx = _history.indexWhere((o) => o.id == id);
      if (idx != -1) _history[idx] = updated;
      _controllers[id]?.add(updated);
    }
  }

  @override
  Stream<Order> trackOrder(String orderId) async* {
    final order = _orders[orderId];
    if (order == null) return;
    yield order;
    final ctrl = _controllers.putIfAbsent(
      orderId,
      () => StreamController<Order>.broadcast(),
    );
    yield* ctrl.stream;
  }

  @override
  Future<List<Order>> getOrderHistory() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return List.unmodifiable(_history);
  }
}
