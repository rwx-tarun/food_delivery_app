import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:food_delivery_app/blocs/auth/auth_bloc.dart';
import 'package:food_delivery_app/blocs/cart/cart_cubit.dart';
import 'package:food_delivery_app/data/models/menu_item.dart';
import 'package:food_delivery_app/data/repositories/auth_repository.dart';

const _burger = MenuItem(
  id: 'm1',
  name: 'Classic Cheeseburger',
  description: 'Beef patty, cheddar',
  price: 8.50,
  imageUrl: '',
);

void main() {
  group('CartCubit', () {
    test('adding the same item twice increments quantity', () {
      final cart = CartCubit()
        ..add(_burger)
        ..add(_burger);
      expect(cart.state.totalCount, 2);
      expect(cart.state.subtotal, 17.0);
    });

    test('decrement removes the line when quantity hits zero', () {
      final cart = CartCubit()
        ..add(_burger)
        ..decrement(_burger.id);
      expect(cart.state.isEmpty, true);
    });
  });

  group('AuthBloc', () {
    blocTest<AuthBloc, AuthState>(
      'emits authenticated on a valid login',
      build: () => AuthBloc(MockAuthRepository()),
      act: (bloc) => bloc.add(
        const AuthLoginRequested(email: 'a@b.com', password: 'secret1'),
      ),
      wait: const Duration(seconds: 2),
      verify: (bloc) => expect(bloc.state.status, AuthStatus.authenticated),
    );

    blocTest<AuthBloc, AuthState>(
      'surfaces an error on a bad login',
      build: () => AuthBloc(MockAuthRepository()),
      act: (bloc) => bloc.add(
        const AuthLoginRequested(email: 'bad', password: '1'),
      ),
      wait: const Duration(seconds: 2),
      verify: (bloc) => expect(bloc.state.error, isNotNull),
    );
  });
}
