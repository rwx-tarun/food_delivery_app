import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../blocs/cart/cart_cubit.dart';
import '../../blocs/restaurant/restaurant_cubit.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/menu_item.dart';
import '../../data/models/restaurant.dart';
import '../widgets/app_image.dart';

class RestaurantDetailScreen extends StatelessWidget {
  final String restaurantId;
  const RestaurantDetailScreen({super.key, required this.restaurantId});

  @override
  Widget build(BuildContext context) {
    final all = context.read<RestaurantCubit>().state.all;
    final matches = all.where((r) => r.id == restaurantId);
    final restaurant = matches.isEmpty ? null : matches.first;

    if (restaurant == null) {
      return const Scaffold(body: Center(child: Text('Restaurant not found')));
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: AppColors.white,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: AppColors.ink),
                  onPressed: () => context.pop(),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: AppImage(url: restaurant.imageUrl),
            ),
          ),
          SliverToBoxAdapter(child: _Header(restaurant: restaurant)),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            sliver: SliverList.separated(
              itemCount: restaurant.menu.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 28, color: AppColors.line),
              itemBuilder: (context, i) => _MenuTile(item: restaurant.menu[i]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const _ViewCartBar(),
    );
  }
}

class _Header extends StatelessWidget {
  final Restaurant restaurant;
  const _Header({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(restaurant.name,
              style:
                  const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(restaurant.cuisine,
              style: const TextStyle(color: AppColors.slate, fontSize: 14)),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.star_rounded, color: AppColors.star, size: 18),
              const SizedBox(width: 4),
              Text(restaurant.rating.toStringAsFixed(1),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(width: 16),
              const Icon(Icons.schedule_rounded,
                  color: AppColors.slate, size: 18),
              const SizedBox(width: 4),
              Text('${restaurant.deliveryMinutes} min'),
              const SizedBox(width: 16),
              const Icon(Icons.pedal_bike_rounded,
                  color: AppColors.slate, size: 18),
              const SizedBox(width: 4),
              Text('Rs ${restaurant.deliveryFee.toStringAsFixed(2)}'),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Menu',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final MenuItem item;
  const _MenuTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (item.isVeg)
                    Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.success),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(Icons.circle,
                          size: 8, color: AppColors.success),
                    ),
                  Flexible(
                    child: Text(item.name,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(item.description,
                  style: const TextStyle(color: AppColors.slate, fontSize: 13)),
              const SizedBox(height: 8),
              Text('Rs ${item.price.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const SizedBox(width: 14),
        Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AppImage(url: item.imageUrl, width: 96, height: 96),
            ),
            const SizedBox(height: 8),
            _AddControl(item: item),
          ],
        ),
      ],
    );
  }
}

class _AddControl extends StatelessWidget {
  final MenuItem item;
  const _AddControl({required this.item});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      buildWhen: (p, c) =>
          (p.items[item.id]?.quantity ?? 0) !=
          (c.items[item.id]?.quantity ?? 0),
      builder: (context, state) {
        final qty = state.items[item.id]?.quantity ?? 0;
        final cart = context.read<CartCubit>();
        if (qty == 0) {
          return SizedBox(
            width: 96,
            height: 34,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.zero,
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => cart.add(item),
              child: const Text('ADD',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          );
        }
        return Container(
          width: 96,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _stepBtn(Icons.remove, () => cart.decrement(item.id)),
              Text('$qty',
                  style: const TextStyle(
                      color: AppColors.white, fontWeight: FontWeight.w700)),
              _stepBtn(Icons.add, () => cart.add(item)),
            ],
          ),
        );
      },
    );
  }

  Widget _stepBtn(IconData icon, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 30,
          height: 34,
          child: Icon(icon, color: AppColors.white, size: 18),
        ),
      );
}

class _ViewCartBar extends StatelessWidget {
  const _ViewCartBar();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        if (state.isEmpty) return const SizedBox.shrink();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: () => context.push('/cart'),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${state.totalCount} item(s)'),
                  const Text('View Cart'),
                  Text('Rs ${state.total.toStringAsFixed(2)}'),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
