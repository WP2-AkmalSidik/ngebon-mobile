import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_note/shared/models/transaction.dart';
import 'package:money_note/shared/providers/cycle_provider.dart';
import 'package:money_note/shared/repositories/transaction_repository.dart';

class TransactionCycleNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setCycle(int cycle) => state = cycle;
}

final transactionCycleProvider = NotifierProvider<TransactionCycleNotifier, int>(TransactionCycleNotifier.new);

class TransactionStatusNotifier extends Notifier<String> {
  @override
  String build() => 'ALL';

  void setStatus(String status) => state = status;
}

final transactionStatusProvider = NotifierProvider<TransactionStatusNotifier, String>(TransactionStatusNotifier.new);

final transactionsProvider = FutureProvider<List<Transaction>>((ref) async {
  final selectedCycle = ref.watch(selectedCycleProvider);
  final status = ref.watch(transactionStatusProvider);

  return ref.read(transactionRepositoryProvider).getTransactions(cycleId: selectedCycle?.id, status: status);
});
