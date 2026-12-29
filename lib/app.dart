import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'blocs/auth/auth_bloc.dart';
import 'blocs/cart/cart_cubit.dart';
import 'blocs/connectivity/connectivity_cubit.dart';
import 'blocs/order/order_cubit.dart';
import 'blocs/restaurant/restaurant_cubit.dart';
import 'blocs/settings/settings_cubit.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/order_repository.dart';
import 'data/repositories/payment_repository.dart';
import 'data/repositories/restaurant_repository.dart';
import 'data/services/order_live_activity_service.dart';

class FoodDeliveryApp extends StatefulWidget {
  final AuthRepository authRepository;
  final RestaurantRepository restaurantRepository;
  final OrderRepository orderRepository;
  final PaymentRepository paymentRepository;
  final SharedPreferences prefs;

  const FoodDeliveryApp({
    super.key,
    required this.authRepository,
    required this.restaurantRepository,
    required this.orderRepository,
    required this.paymentRepository,
    required this.prefs,
  });

  @override
  State<FoodDeliveryApp> createState() => _FoodDeliveryAppState();
}

class _FoodDeliveryAppState extends State<FoodDeliveryApp> {
  late final AuthBloc _authBloc = AuthBloc(widget.authRepository);
  late final AppRouter _appRouter = AppRouter(_authBloc);
  late final OrderLiveActivityService _liveActivity =
      OrderLiveActivityService(widget.orderRepository);

  @override
  void initState() {
    super.initState();
    _liveActivity.clearStale();
  }

  @override
  void dispose() {
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: widget.authRepository),
        RepositoryProvider.value(value: widget.restaurantRepository),
        RepositoryProvider.value(value: widget.orderRepository),
        RepositoryProvider.value(value: widget.paymentRepository),
        RepositoryProvider.value(value: _liveActivity),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: _authBloc),
          BlocProvider(
            create: (_) => RestaurantCubit(widget.restaurantRepository)..load(),
          ),
          BlocProvider(create: (_) => CartCubit()),
          BlocProvider(create: (_) => SettingsCubit(widget.prefs)),
          BlocProvider(create: (_) => OrderCubit(widget.orderRepository)),
          BlocProvider(create: (_) => ConnectivityCubit()),
        ],
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, settings) {
            return MaterialApp.router(
              title: 'Foodie',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: settings.themeMode,
              locale: Locale(settings.language),
              supportedLocales: const [
                Locale('en'),
                Locale('hi'),
                Locale('ta'),
                Locale('te'),
              ],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              routerConfig: _appRouter.router,
            );
          },
        ),
      ),
    );
  }
}
