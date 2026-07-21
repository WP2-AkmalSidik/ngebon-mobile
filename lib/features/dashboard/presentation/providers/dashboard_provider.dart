import 'package:money_note/shared/models/transaction.dart';
import 'package:money_note/shared/repositories/transaction_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dashboard_provider.g.dart';

class DashboardSummary {
  final double totalBalance;
  final double totalIncome;
  final double totalExpense;
  final List<Transaction> recentTransactions;
  final bool isLoading;

  DashboardSummary({
    required this.totalBalance,
    required this.totalIncome,
    required this.totalExpense,
    required this.recentTransactions,
    this.isLoading = false,
  });
}

@riverpod
DashboardSummary dashboardSummary(Ref ref) {
  final transactionsAsync = ref.watch(transactionsStreamProvider);
  
  return transactionsAsync.when(
    data: (transactions) {
      double income = 0;
      double expense = 0;
      
      for (var t in transactions) {
        if (t.type == TransactionType.income) {
          income += t.amount;
        } else {
          expense += t.amount;
        }
      }
      
      final today = DateTime.now();
      final recent = transactions.where((t) => 
        t.date.year == today.year && 
        t.date.month == today.month && 
        t.date.day == today.day
      ).toList();
      
      return DashboardSummary(
        totalBalance: income - expense,
        totalIncome: income,
        totalExpense: expense,
        recentTransactions: recent,
      );
    },
    loading: () => DashboardSummary(totalBalance: 0, totalIncome: 0, totalExpense: 0, recentTransactions: [], isLoading: true),
    error: (_, __) => DashboardSummary(totalBalance: 0, totalIncome: 0, totalExpense: 0, recentTransactions: []),
  );
}
