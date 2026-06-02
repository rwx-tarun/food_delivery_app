import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/restaurant.dart';
import '../../data/repositories/restaurant_repository.dart';

enum LoadStatus { initial, loading, success, failure }

class RestaurantState extends Equatable {
  final LoadStatus status;
  final List<Restaurant> all;
  final String selectedCategory;
  final String query;
  final String? error;

  const RestaurantState({
    this.status = LoadStatus.initial,
    this.all = const [],
    this.selectedCategory = 'All',
    this.query = '',
    this.error,
  });

  /// Restaurants after category + search filters are applied.
  List<Restaurant> get visible {
    return all.where((r) {
      final matchesCategory = selectedCategory == 'All' ||
          r.categories.contains(selectedCategory);
      final matchesQuery = query.isEmpty ||
          r.name.toLowerCase().contains(query.toLowerCase()) ||
          r.cuisine.toLowerCase().contains(query.toLowerCase());
      return matchesCategory && matchesQuery;
    }).toList();
  }

  RestaurantState copyWith({
    LoadStatus? status,
    List<Restaurant>? all,
    String? selectedCategory,
    String? query,
    String? error,
  }) {
    return RestaurantState(
      status: status ?? this.status,
      all: all ?? this.all,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      query: query ?? this.query,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, all, selectedCategory, query, error];
}

class RestaurantCubit extends Cubit<RestaurantState> {
  final RestaurantRepository _repository;

  RestaurantCubit(this._repository) : super(const RestaurantState());

  List<String> get categories => _repository.categories;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final data = await _repository.fetchRestaurants();
      emit(state.copyWith(status: LoadStatus.success, all: data));
    } catch (e) {
      emit(state.copyWith(status: LoadStatus.failure, error: e.toString()));
    }
  }

  void selectCategory(String category) =>
      emit(state.copyWith(selectedCategory: category));

  void search(String query) => emit(state.copyWith(query: query));
}
