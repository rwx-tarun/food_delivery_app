import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/cart/cart_cubit.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/cart_item.dart';
import '../widgets/app_image.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cloud,
      appBar: AppBar(
        title: const Text('Your Cart',
            style: TextStyle(fontWeight: FontWeight.w600)),
        leading: const BackButton(),
      ),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_bag_outlined,
                      size: 72, color: AppColors.slate),
                  SizedBox(height: 12),
                  Text('Your cart is empty',
                      style: TextStyle(color: AppColors.slate, fontSize: 16)),
                ],
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              ...state.lines.map((line) => _CartTile(line: line)),
              const SizedBox(height: 8),
              _Summary(state: state),
            ],
          );
        },
      ),
      bottomNavigationBar: const _CheckoutBar(),
    );
  }
}

class _CartTile extends StatelessWidget {
  final CartItem line;
  const _CartTile({required this.line});

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartCubit>();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AppImage(url: line.item.imageUrl, width: 64, height: 64),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('Rs ${line.item.price.toStringAsFixed(2)}',
                    style: const TextStyle(color: AppColors.slate)),
              ],
            ),
          ),
          Row(
            children: [
              _circleBtn(Icons.remove, () => cart.decrement(line.item.id)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('${line.quantity}',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              _circleBtn(Icons.add, () => cart.add(line.item)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.cloud,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.ink),
        ),
      );
}

class _Summary extends StatelessWidget {
  final CartState state;
  const _Summary({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _row('Subtotal', state.subtotal),
          const SizedBox(height: 10),
          _row('Delivery fee', state.deliveryFee),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: AppColors.line, height: 1),
          ),
          _row('Total', state.total, bold: true),
        ],
      ),
    );
  }

  Widget _row(String label, double value, {bool bold = false}) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      fontSize: bold ? 16 : 14,
      color: bold ? AppColors.ink : AppColors.slate,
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

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        if (state.isEmpty) return const SizedBox.shrink();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: () => _placeOrder(context),
              child: Text('Checkout • Rs ${state.total.toStringAsFixed(2)}'),
            ),
          ),
        );
      },
    );
  }

  void _placeOrder(BuildContext context) => context.push('/checkout');
}
