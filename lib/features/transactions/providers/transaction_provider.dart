import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/transaction.dart';
import '../repositories/transaction_repository.dart';

enum TxFilter { all, sent, received }

final transactionRepositoryProvider =
    Provider<TransactionRepository>((ref) => TransactionRepository());

// State

class TransactionListState {
  const TransactionListState({
    this.transactions = const AsyncValue.loading(),
    this.filter = TxFilter.all,
  });

  final AsyncValue<List<WalletTransaction>> transactions;
  final TxFilter filter;

  List<WalletTransaction> get filtered {
    final all = transactions.valueOrNull ?? [];
    return switch (filter) {
      TxFilter.all => all,
      TxFilter.sent =>
        all.where((t) => t.type == TxType.send && !t.isCredit).toList(),
      TxFilter.received => all.where((t) => t.isCredit).toList(),
    };
  }

  TransactionListState copyWith({
    AsyncValue<List<WalletTransaction>>? transactions,
    TxFilter? filter,
  }) {
    return TransactionListState(
      transactions: transactions ?? this.transactions,
      filter: filter ?? this.filter,
    );
  }
}

// Notifier

class TransactionListNotifier extends StateNotifier<TransactionListState> {
  TransactionListNotifier(this._repo) : super(const TransactionListState()) {
    load();
  }

  final TransactionRepository _repo;

  Future<void> load() async {
    state = state.copyWith(transactions: const AsyncValue.loading());
    try {
      final list = await _repo.fetchTransactions();
      state = state.copyWith(transactions: AsyncValue.data(list));
    } catch (e, st) {
      state = state.copyWith(transactions: AsyncValue.error(e, st));
    }
  }

  void setFilter(TxFilter filter) => state = state.copyWith(filter: filter);
}

// Provider

final transactionListProvider =
    StateNotifierProvider<TransactionListNotifier, TransactionListState>((ref) {
  return TransactionListNotifier(ref.read(transactionRepositoryProvider));
});
