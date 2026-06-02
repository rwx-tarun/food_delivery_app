import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/order.dart';
import '../../data/repositories/order_repository.dart';

enum OrderLoadStatus { initial, loading, success, failure }

class OrderState extends Equatable {
  final OrderLoadStatus historyStatus;
  final List<Order> history;
  final Order? tracked;
  final String? error;

  const OrderState({
    this.historyStatus = OrderLoadStatus.initial,
    this.history = const [],
    this.tracked,
    this.error,
  });

  OrderState copyWith({
    OrderLoadStatus? historyStatus,
    List<Order>? history,
    Order? tracked,
    String? error,
    bool clearTracked = false,
  }) =>
      OrderState(
        historyStatus: historyStatus ?? this.historyStatus,
        history: history ?? this.history,
        tracked: clearTracked ? null : (tracked ?? this.tracked),
        error: error ?? this.error,
      );

  @override
  List<Object?> get props => [historyStatus, history, tracked, error];
}

class OrderCubit extends Cubit<OrderState> {
  final OrderRepository _repo;
  StreamSubscription<Order>? _trackingSub;

  OrderCubit(this._repo) : super(const OrderState());

  Future<void> loadHistory() async {
    emit(state.copyWith(historyStatus: OrderLoadStatus.loading));
    try {
      final orders = await _repo.getOrderHistory();
      emit(state.copyWith(historyStatus: OrderLoadStatus.success, history: orders));
    } catch (e) {
      emit(state.copyWith(historyStatus: OrderLoadStatus.failure, error: e.toString()));
    }
  }

  void trackOrder(String orderId) {
    _trackingSub?.cancel();
    _trackingSub = _repo.trackOrder(orderId).listen(
      (o) => emit(state.copyWith(tracked: o)),
      onError: (_) {},
    );
  }

  void stopTracking() {
    _trackingSub?.cancel();
    _trackingSub = null;
    emit(state.copyWith(clearTracked: true));
  }

  @override
  Future<void> close() {
    _trackingSub?.cancel();
    return super.close();
  }
}
