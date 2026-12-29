import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:live_activities/live_activities.dart';

import '../models/order.dart';
import '../repositories/order_repository.dart';

/// Shows the progress of an order outside the app: Dynamic Island and lock
/// screen on iOS, a live notification on Android.
///
/// The UI itself is native:
///  * iOS: `ios/OrderWidget/OrderWidget.swift`
///  * Android: `OrderActivityManager.kt`
///
/// Updates only arrive while the app is running, as there is no push backend.
class OrderLiveActivityService {
  OrderLiveActivityService(this._orders, {LiveActivities? plugin})
      : _plugin = plugin ?? LiveActivities();

  /// Must match the App Group in both iOS entitlements files and the widget.
  static const appGroupId = 'group.com.zesty.food';

  /// How long the final status stays visible.
  static const _finalStatusDuration = Duration(seconds: 10);

  final OrderRepository _orders;
  final LiveActivities _plugin;
  final _subscriptions = <String, StreamSubscription<Order>>{};
  Future<void> _queue = Future.value();

  static bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  /// Removes activities left over from a previous run. Mock orders live in
  /// memory, so nothing could update those any more.
  Future<void> clearStale() => _guard(() async {
        await _plugin.init(
          appGroupId: appGroupId,
          requestAndroidNotificationPermission: false,
        );
        await _plugin.endAllActivities();
      });

  /// Starts showing [orderId] and keeps it updated until it is finished.
  /// Asks for the notification permission on Android 13+ the first time.
  Future<void> follow(String orderId) => _guard(() async {
        await _plugin.init(appGroupId: appGroupId);
        await _subscriptions.remove(orderId)?.cancel();
        _subscriptions[orderId] = _orders.trackOrder(orderId).listen(
          // Queued so that a slow update can never overwrite a newer one.
          (order) => _queue = _queue.then((_) => _guard(() => _show(order))),
          onError: (Object e) => debugPrint('Live activity tracking: $e'),
        );
      });

  Future<void> _show(Order order) async {
    if (await _plugin.areActivitiesEnabled()) {
      await _plugin.createOrUpdateActivity(
        order.id,
        {
          'restaurant': order.restaurantName,
          'status': order.status.label,
          'message': order.status.description,
          'step': order.status.index,
        },
        iOSEnableRemoteUpdates: false,
      );
    }

    if (order.status == OrderStatus.delivered ||
        order.status == OrderStatus.cancelled) {
      unawaited(_subscriptions.remove(order.id)?.cancel());
      Timer(_finalStatusDuration,
          () => _guard(() => _plugin.endActivity(order.id)));
    }
  }

  /// A live activity is a nice-to-have: it must never break ordering.
  Future<void> _guard(Future<void> Function() action) async {
    if (!_supported) return;
    try {
      await action();
    } catch (e) {
      debugPrint('Live activity error: $e');
    }
  }
}
