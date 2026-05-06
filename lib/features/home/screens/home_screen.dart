import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/balance_card.dart';
import '../../../shared/widgets/quick_action_button.dart';
import '../../../shared/widgets/transaction_tile.dart';
import '../../auth/providers/auth_provider.dart';
import '../../transactions/providers/transaction_provider.dart';
import '../../wallet/providers/wallet_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final txState = ref.watch(transactionListProvider);
    final greeting = userAsync.valueOrNull?.fullName.split(' ').first ?? 'there';

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 82,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, $greeting',
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            const Text(
              'Your wallet is ready',
              style: TextStyle(
                color: AppColors.muted,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.primaryLight,
              child: IconButton(
                onPressed: () => context.push('/profile'),
                icon: const Icon(
                  Icons.person_rounded,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(walletProvider);
          await ref.read(transactionListProvider.notifier).load();
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            const BalanceCard(),
            const SizedBox(height: 26),
            Row(
              children: [
                QuickActionButton(
                  icon: Icons.add_rounded,
                  label: 'Add Money',
                  onTap: () => context.push('/add-money'),
                ),
                const SizedBox(width: 12),
                QuickActionButton(
                  icon: Icons.send_rounded,
                  label: 'Send Money',
                  onTap: () => context.push('/send-money'),
                ),
                const SizedBox(width: 12),
                QuickActionButton(
                  icon: Icons.receipt_long_rounded,
                  label: 'Transactions',
                  onTap: () => context.go('/transactions'),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Activity',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/transactions'),
                  child: const Text('View all'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            txState.transactions.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (_, __) => const Text(
                'Could not load transactions.',
                style: TextStyle(color: AppColors.muted),
              ),
              data: (_) {
                final recent =
                    (txState.transactions.valueOrNull ?? []).take(4).toList();
                if (recent.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: Text(
                      'No transactions yet. Add money to get started!',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  );
                }
                return Column(
                  children: recent
                      .map((t) => TransactionTile(transaction: t))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (i) {
          if (i == 1) context.go('/transactions');
          if (i == 2) context.go('/profile');
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_rounded), label: 'Transactions'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded), label: 'Profile'),
        ],
      ),
    );
  }
}
