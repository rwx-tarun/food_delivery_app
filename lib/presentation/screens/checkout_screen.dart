import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/cart/cart_cubit.dart';
import '../../blocs/checkout/checkout_cubit.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/payment_method.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/payment_repository.dart';
import '../../data/services/order_live_activity_service.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => CheckoutCubit(
        orderRepo: ctx.read<OrderRepository>(),
        paymentRepo: ctx.read<PaymentRepository>(),
        liveActivity: ctx.read<OrderLiveActivityService>(),
      ),
      child: const _CheckoutView(),
    );
  }
}

class _CheckoutView extends StatefulWidget {
  const _CheckoutView();

  @override
  State<_CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<_CheckoutView> {
  final _addressCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CheckoutCubit, CheckoutState>(
      listener: (context, state) {
        if (state.status == CheckoutStatus.failure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(
              content: Text(state.error ?? 'Something went wrong.'),
              backgroundColor: AppColors.error,
            ));
          context.read<CheckoutCubit>().reset();
        }
        if (state.status == CheckoutStatus.success &&
            state.placedOrder != null) {
          context.read<CartCubit>().clear();
          context.go('/order/${state.placedOrder!.id}');
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.cloud,
        appBar: AppBar(
          title: const Text('Checkout',
              style: TextStyle(fontWeight: FontWeight.w600)),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
            children: [
              _card(children: [
                _sectionTitle('Delivery Address'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addressCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Enter your full delivery address',
                    prefixIcon: Icon(Icons.location_on_rounded),
                  ),
                  maxLines: 2,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Address is required'
                      : null,
                  onChanged: (v) => context.read<CheckoutCubit>().setAddress(v),
                ),
              ]),
              const SizedBox(height: 16),
              _PaymentSection(),
              const SizedBox(height: 16),
              _OrderSummaryCard(),
            ],
          ),
        ),
        bottomNavigationBar: _PlaceOrderBar(formKey: _formKey),
      ),
    );
  }

  Widget _card({required List<Widget> children}) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      );

  Widget _sectionTitle(String text) => Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      );
}

class _PaymentSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final methods = [
      (PaymentMethod.card, Icons.credit_card_rounded, 'Credit / Debit Card'),
      (PaymentMethod.razorpay, Icons.account_balance_wallet_rounded, 'Razorpay'),
      if (!kIsWeb && (Platform.isIOS || Platform.isMacOS))
        (PaymentMethod.applePay, Icons.apple, 'Apple Pay'),
      if (!kIsWeb && Platform.isAndroid)
        (PaymentMethod.googlePay, Icons.g_mobiledata_rounded, 'Google Pay'),
      (PaymentMethod.cod, Icons.money_rounded, 'Cash on Delivery'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: BlocBuilder<CheckoutCubit, CheckoutState>(
        buildWhen: (p, c) => p.paymentMethod != c.paymentMethod,
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text('Payment Method',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
              ...methods.map((m) {
                final (method, icon, label) = m;
                return RadioListTile<PaymentMethod>(
                  value: method,
                  groupValue: state.paymentMethod,
                  onChanged: (v) =>
                      context.read<CheckoutCubit>().setPaymentMethod(v!),
                  activeColor: AppColors.primary,
                  secondary: Icon(icon, color: AppColors.slate),
                  title: Text(label, style: const TextStyle(fontSize: 15)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, cart) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Order Summary',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 12),
              ...cart.lines.map((line) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${line.quantity}× ${line.item.name}',
                            style: const TextStyle(color: AppColors.slate),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text('Rs ${line.lineTotal.toStringAsFixed(2)}'),
                      ],
                    ),
                  )),
              const Divider(height: 24),
              _row(context, 'Subtotal', cart.subtotal),
              const SizedBox(height: 8),
              _row(context, 'Delivery Fee', cart.deliveryFee),
              const Divider(height: 24),
              _row(context, 'Total', cart.total, bold: true),
            ],
          ),
        );
      },
    );
  }

  Widget _row(BuildContext context, String label, double value,
      {bool bold = false}) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      fontSize: bold ? 16 : 14,
      color: bold ? null : AppColors.slate,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text('Rs ${value.toStringAsFixed(2)}', style: style),
      ],
    );
  }
}

class _PlaceOrderBar extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  const _PlaceOrderBar({required this.formKey});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CheckoutCubit, CheckoutState>(
      buildWhen: (p, c) => p.status != c.status,
      builder: (context, checkState) {
        return BlocBuilder<CartCubit, CartState>(
          builder: (context, cart) {
            final loading = checkState.status == CheckoutStatus.processing;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: loading
                      ? null
                      : () {
                          if (formKey.currentState?.validate() ?? false) {
                            context
                                .read<CheckoutCubit>()
                                .placeOrder(cart: cart);
                          }
                        },
                  child: loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: AppColors.white, strokeWidth: 2.5),
                        )
                      : Text(
                          'Place Order • Rs ${cart.total.toStringAsFixed(2)}'),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
