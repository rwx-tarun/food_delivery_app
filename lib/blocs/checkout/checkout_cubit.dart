import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/address.dart';
import '../../data/models/order.dart';
import '../../data/models/payment_method.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/payment_repository.dart';
import '../../data/services/order_live_activity_service.dart';
import '../cart/cart_cubit.dart';

enum CheckoutStatus { idle, processing, success, failure }

class CheckoutState extends Equatable {
  final DeliveryAddress? address;
  final PaymentMethod paymentMethod;
  final CheckoutStatus status;
  final String? error;
  final Order? placedOrder;

  const CheckoutState({
    this.address,
    this.paymentMethod = PaymentMethod.card,
    this.status = CheckoutStatus.idle,
    this.error,
    this.placedOrder,
  });

  bool get canSubmit => address != null && address!.fullAddress.trim().isNotEmpty;

  CheckoutState copyWith({
    DeliveryAddress? address,
    PaymentMethod? paymentMethod,
    CheckoutStatus? status,
    String? error,
    Order? placedOrder,
    bool clearError = false,
  }) =>
      CheckoutState(
        address: address ?? this.address,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        status: status ?? this.status,
        error: clearError ? null : (error ?? this.error),
        placedOrder: placedOrder ?? this.placedOrder,
      );

  @override
  List<Object?> get props => [address, paymentMethod, status, error, placedOrder];
}

class CheckoutCubit extends Cubit<CheckoutState> {
  final OrderRepository _orders;
  final PaymentRepository _payments;
  final OrderLiveActivityService? _liveActivity;

  CheckoutCubit({
    required OrderRepository orderRepo,
    required PaymentRepository paymentRepo,
    OrderLiveActivityService? liveActivity,
  })
      : _orders = orderRepo,
        _payments = paymentRepo,
        _liveActivity = liveActivity,
        super(const CheckoutState());

  void setAddress(String full, {String label = 'Home'}) =>
      emit(state.copyWith(address: DeliveryAddress(label: label, fullAddress: full)));

  void setPaymentMethod(PaymentMethod method) =>
      emit(state.copyWith(paymentMethod: method));

  Future<void> placeOrder({required CartState cart, String restaurantName = 'Your Order'}) async {
    if (!state.canSubmit) {
      emit(state.copyWith(error: 'Please enter a delivery address.'));
      return;
    }

    emit(state.copyWith(status: CheckoutStatus.processing, clearError: true));

    try {
      final tempId = 'tmp_${DateTime.now().millisecondsSinceEpoch}';
      final payResult = await _payments.processPayment(
        amount: cart.total,
        currency: 'INR',
        method: state.paymentMethod,
        orderId: tempId,
      );

      if (!payResult.success) {
        emit(state.copyWith(
          status: CheckoutStatus.failure,
          error: payResult.error ?? 'Payment failed.',
        ));
        return;
      }

      final order = await _orders.placeOrder(
        cartItems: cart.lines,
        restaurantName: restaurantName,
        address: state.address!,
        paymentMethod: state.paymentMethod,
        deliveryFee: cart.deliveryFee,
      );

      unawaited(_liveActivity?.follow(order.id));
      emit(state.copyWith(status: CheckoutStatus.success, placedOrder: order));
    } catch (e) {
      emit(state.copyWith(status: CheckoutStatus.failure, error: e.toString()));
    }
  }

  void reset() => emit(const CheckoutState());
}
