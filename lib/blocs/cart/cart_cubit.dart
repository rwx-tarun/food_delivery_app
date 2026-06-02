import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/cart_item.dart';
import '../../data/models/menu_item.dart';

class CartState extends Equatable {
  final Map<String, CartItem> items; // keyed by MenuItem.id
  final double deliveryFee;

  const CartState({this.items = const {}, this.deliveryFee = 1.99});

  List<CartItem> get lines => items.values.toList();

  int get totalCount =>
      items.values.fold(0, (sum, line) => sum + line.quantity);

  double get subtotal =>
      items.values.fold(0, (sum, line) => sum + line.lineTotal);

  double get total => items.isEmpty ? 0 : subtotal + deliveryFee;

  bool get isEmpty => items.isEmpty;

  CartState copyWith({Map<String, CartItem>? items, double? deliveryFee}) =>
      CartState(
        items: items ?? this.items,
        deliveryFee: deliveryFee ?? this.deliveryFee,
      );

  @override
  List<Object?> get props => [items, deliveryFee];
}

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  void add(MenuItem item) {
    final next = Map<String, CartItem>.from(state.items);
    final existing = next[item.id];
    next[item.id] = existing == null
        ? CartItem(item: item)
        : existing.copyWith(quantity: existing.quantity + 1);
    emit(state.copyWith(items: next));
  }

  void decrement(String itemId) {
    final next = Map<String, CartItem>.from(state.items);
    final existing = next[itemId];
    if (existing == null) return;
    if (existing.quantity <= 1) {
      next.remove(itemId);
    } else {
      next[itemId] = existing.copyWith(quantity: existing.quantity - 1);
    }
    emit(state.copyWith(items: next));
  }

  void removeLine(String itemId) {
    final next = Map<String, CartItem>.from(state.items)..remove(itemId);
    emit(state.copyWith(items: next));
  }

  void clear() => emit(const CartState());

  int quantityOf(String itemId) => state.items[itemId]?.quantity ?? 0;
}
