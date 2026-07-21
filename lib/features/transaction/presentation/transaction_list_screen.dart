import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_note/core/theme/app_colors.dart';
import 'package:money_note/shared/repositories/transaction_repository.dart';
import 'package:money_note/shared/models/transaction.dart';
import 'package:intl/intl.dart';

class TransactionCycleNotifier extends Notifier<int> {
  @override
  int build() => 0;
}
final transactionCycleProvider = NotifierProvider<TransactionCycleNotifier, int>(TransactionCycleNotifier.new);

class TransactionStatusNotifier extends Notifier<String> {
  @override
  String build() => 'ALL';
}
final transactionStatusProvider = NotifierProvider<TransactionStatusNotifier, String>(TransactionStatusNotifier.new);

final transactionsProvider = FutureProvider.autoDispose<List<Transaction>>((ref) async {
  final cycle = ref.watch(transactionCycleProvider);
  final status = ref.watch(transactionStatusProvider);
  
  final timer = Timer(const Duration(seconds: 30), () {
    if (ref.exists(transactionsProvider)) {
      ref.invalidateSelf();
    }
  });
  ref.onDispose(timer.cancel);
  
  return ref.read(transactionRepositoryProvider).getTransactions(cycle: cycle, status: status);
});

class TransactionListScreen extends ConsumerWidget {
  const TransactionListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsState = ref.watch(transactionsProvider);
    final selectedCycle = ref.watch(transactionCycleProvider);
    final selectedStatus = ref.watch(transactionStatusProvider);

    final cycles = {0: 'Siklus Ini', 1: '1 Siklus Lalu', 2: '2 Siklus Lalu', 3: '3 Siklus Lalu'};
    final statuses = {'ALL': 'Semua', 'IN': 'Masuk', 'OUT': 'Keluar', 'NEEDS_REVIEW': 'Tinjau'};

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Riwayat Pencatatan',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'PILIH SIKLUS',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: cycles.entries.map((e) => Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: _buildFilterChip(
                          text: e.value,
                          isSelected: selectedCycle == e.key,
                          onTap: () => ref.read(transactionCycleProvider.notifier).state = e.key,
                        ),
                      )).toList(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'STATUS ALIRAN',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: statuses.entries.map((e) => Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: _buildFilterChip(
                          text: e.value,
                          isSelected: selectedStatus == e.key,
                          onTap: () => ref.read(transactionStatusProvider.notifier).state = e.key,
                          isOutline: true,
                        ),
                      )).toList(),
                    ),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: transactionsState.when(
                data: (transactions) {
                  if (transactions.isEmpty) {
                    return RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () async {
                        ref.invalidate(transactionsProvider);
                        try {
                          await ref.read(transactionsProvider.future);
                        } catch (_) {}
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          height: MediaQuery.of(context).size.height * 0.5,
                          child: _buildEmptyState(),
                        ),
                      ),
                    );
                  }
                  
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () async {
                      ref.invalidate(transactionsProvider);
                      try {
                        await ref.read(transactionsProvider.future);
                      } catch (_) {}
                    },
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: transactions.length,
                      separatorBuilder: (context, index) => const Divider(color: AppColors.surface),
                    itemBuilder: (context, index) {
                      final t = transactions[index];
                      final isIncome = t.direction == 'IN';
                      final currencyFormatter = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);
                      
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                            color: isIncome ? AppColors.primary : AppColors.secondary,
                          ),
                        ),
                        title: Text(t.counterpartyName ?? t.sourcePlatform ?? 'Transaksi'),
                        subtitle: Text(
                          DateFormat('dd MMM yyyy, HH:mm').format(t.transactionDate),
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        ),
                        trailing: Text(
                          '${isIncome ? '+' : '-'}${currencyFormatter.format(t.amount)}',
                          style: TextStyle(
                            color: isIncome ? AppColors.primary : AppColors.secondary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      );
                    },
                  ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Center(child: Text('Error: $err', style: const TextStyle(color: AppColors.error))),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({required String text, required bool isSelected, required VoidCallback onTap, bool isOutline = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected && !isOutline ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: isOutline && isSelected ? Border.all(color: AppColors.primary, width: 1.5) : null,
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected && !isOutline ? Colors.black : (isSelected ? AppColors.primary : AppColors.textSecondary),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.receipt_long,
          size: 64,
          color: AppColors.surface,
        ),
        const SizedBox(height: 16),
        const Text(
          'Tidak ada transaksi',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Silakan ubah filter pencarian Anda.',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
