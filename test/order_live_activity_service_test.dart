import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_activities/live_activities.dart';

import 'package:food_delivery_app/data/models/address.dart';
import 'package:food_delivery_app/data/models/order.dart';
import 'package:food_delivery_app/data/models/payment_method.dart';
import 'package:food_delivery_app/data/repositories/order_repository.dart';
import 'package:food_delivery_app/data/services/order_live_activity_service.dart';

class _FakePlugin extends Fake implements LiveActivities {
  final shown = <String>[];
  final ended = <String>[];
  bool enabled = true;
  bool fail = false;

  @override
  Future init({
    required String appGroupId,
    String? urlScheme,
    bool requestAndroidNotificationPermission = true,
  }) async {
    if (fail) throw Exception('no plugin');
  }

  @override
  Future<bool> areActivitiesEnabled() async => enabled;

  @override
  Future createOrUpdateActivity(
    String activityId,
    Map<String, dynamic> data, {
    String? activityTag,
    bool removeWhenAppIsKilled = false,
    bool iOSEnableRemoteUpdates = true,
    Duration? staleIn,
    double? relevanceScore,
  }) async =>
      shown.add('$activityId:${data['step']}:${data['status']}');

  @override
  Future endActivity(String activityId, {String? activityTag}) async =>
      ended.add(activityId);
}

class _FakeOrders extends Fake implements OrderRepository {
  final controller = StreamController<Order>();

  @override
  Stream<Order> trackOrder(String orderId) => controller.stream;
}

Order _order(OrderStatus status) => Order(
      id: 'ORD-1',
      restaurantName: 'Curry House',
      items: const [],
      address: const DeliveryAddress(label: 'Home', fullAddress: 'Street 1'),
      paymentMethod: PaymentMethod.card,
      subtotal: 1,
      deliveryFee: 1,
      total: 2,
      status: status,
      createdAt: DateTime(2026),
    );

void main() {
  late _FakePlugin plugin;
  late _FakeOrders orders;
  late OrderLiveActivityService service;

  void create() {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    plugin = _FakePlugin();
    orders = _FakeOrders();
    service = OrderLiveActivityService(orders, plugin: plugin);
  }

  setUp(create);
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  testWidgets('shows every status in order, then ends', (tester) async {
    create(); // Again, so that everything runs on the test's fake clock.
    await service.follow('ORD-1');
    for (final s in [
      OrderStatus.confirmed,
      OrderStatus.preparing,
      OrderStatus.onTheWay,
      OrderStatus.delivered,
    ]) {
      orders.controller.add(_order(s));
    }
    await tester.pump();
    expect(plugin.shown, [
      'ORD-1:0:Order Confirmed',
      'ORD-1:1:Preparing',
      'ORD-1:2:On the Way',
      'ORD-1:3:Delivered',
    ]);
    expect(plugin.ended, isEmpty);

    await tester.pump(const Duration(seconds: 10));
    expect(plugin.ended, ['ORD-1']);
    debugDefaultTargetPlatformOverride = null;
  });

  test('shows nothing when the user turned activities off', () async {
    plugin.enabled = false;
    await service.follow('ORD-1');
    orders.controller.add(_order(OrderStatus.preparing));
    await pumpEventQueue();
    expect(plugin.shown, isEmpty);
  });

  test('a plugin error never reaches the caller', () async {
    plugin.fail = true;
    await expectLater(service.follow('ORD-1'), completes);
  });

  test('does nothing on unsupported platforms', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await service.follow('ORD-1');
    expect(orders.controller.hasListener, isFalse);
  });
}
