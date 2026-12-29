import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/repositories/auth_repository.dart';
// import 'data/repositories/firebase_auth_repository.dart';
import 'data/repositories/order_repository.dart';
import 'data/repositories/payment_repository.dart';
import 'data/repositories/restaurant_repository.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final prefs = await SharedPreferences.getInstance();

  runApp(
    FoodDeliveryApp(
      authRepository: MockAuthRepository(),
      // authRepository: FirebaseAuthRepository(),
      restaurantRepository: MockRestaurantRepository(),
      orderRepository: MockOrderRepository(),
      paymentRepository: MockPaymentRepository(),
      prefs: prefs,
    ),
  );
}
