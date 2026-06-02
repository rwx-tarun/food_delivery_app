import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../blocs/order/order_cubit.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/order.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    context.read<OrderCubit>().loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrderCubit, OrderState>(
      buildWhen: (p, c) =>
          p.historyStatus != c.historyStatus || p.history != c.history,
      builder: (context, state) {
        if (state.historyStatus == OrderLoadStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.history.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.receipt_long_rounded, size: 72, color: AppColors.slate.withAlpha(100)),
                const SizedBox(height: 12),
                const Text('No orders yet',
                    style: TextStyle(color: AppColors.slate, fontSize: 16)),
                const SizedBox(height: 6),
                const Text('Your order history will appear here',
                    style: TextStyle(color: AppColors.slate, fontSize: 13)),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => context.read<OrderCubit>().loadHistory(),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            itemCount: state.history.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) =>
                _OrderCard(order: state.history[i]),
          ),
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d, h:mm a').format(order.createdAt);

    return GestureDetector(
      onTap: () => context.push('/order/${order.id}'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.restaurantName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${order.items.length} item${order.items.length != 1 ? 's' : ''} • $dateStr',
                        style: const TextStyle(
                            color: AppColors.slate, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(status: order.status),
              ],
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.id,
                  style: const TextStyle(
                      color: AppColors.slate,
                      fontSize: 12,
                      fontFamily: 'monospace'),
                ),
                Text(
                  'Rs ${order.total.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final OrderStatus status;
  const _StatusBadge({required this.status});

  Color get _bg => switch (status) {
        OrderStatus.confirmed => const Color(0xFFEFF6FF),
        OrderStatus.preparing => const Color(0xFFFFFBEB),
        OrderStatus.onTheWay => const Color(0xFFEFF6FF),
        OrderStatus.delivered => const Color(0xFFF0FDF4),
        OrderStatus.cancelled => const Color(0xFFFEF2F2),
      };

  Color get _fg => switch (status) {
        OrderStatus.confirmed => const Color(0xFF1D4ED8),
        OrderStatus.preparing => const Color(0xFFB45309),
        OrderStatus.onTheWay => const Color(0xFF1D4ED8),
        OrderStatus.delivered => AppColors.success,
        OrderStatus.cancelled => AppColors.error,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
            color: _fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
