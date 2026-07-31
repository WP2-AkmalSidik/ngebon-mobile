import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_note/core/theme/app_colors.dart';
import 'package:money_note/shared/repositories/transaction_repository.dart';
import 'package:money_note/shared/models/transaction.dart';
import 'package:intl/intl.dart';
import 'package:money_note/shared/widgets/cycle_dropdown.dart';
import 'package:money_note/shared/providers/cycle_provider.dart';
import 'package:url_launcher/url_launcher.dart';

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

final transactionsProvider = FutureProvider<List<Transaction>>((ref) async {
  final selectedCycle = ref.watch(selectedCycleProvider);
  final status = ref.watch(transactionStatusProvider);
  
  final timer = Timer(const Duration(seconds: 30), () {
    ref.invalidateSelf();
  });
  ref.onDispose(timer.cancel);
  
  return ref.read(transactionRepositoryProvider).getTransactions(cycleId: selectedCycle?.id, status: status);
});

class TransactionListScreen extends ConsumerWidget {
  const TransactionListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsState = ref.watch(transactionsProvider);
    final selectedStatus = ref.watch(transactionStatusProvider);
    final selectedCycle = ref.watch(selectedCycleProvider);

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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Riwayat',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          if (selectedCycle != null) {
                            launchUrl(Uri.parse('https://jodev.my.id/print/${selectedCycle.id}'));
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Pilih siklus terlebih dahulu')),
                            );
                          }
                        },
                        icon: const Icon(Icons.print, size: 16),
                        label: const Text('Print', style: TextStyle(fontWeight: FontWeight.w500)),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: const CycleDropdown(isExpanded: true),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.surface, // bg-neutral-900
                            borderRadius: BorderRadius.circular(12), // rounded-xl
                            border: Border.all(color: AppColors.surface.withValues(alpha: 0.5)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedStatus,
                              icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textSecondary, size: 20),
                              isDense: true,
                              isExpanded: true,
                              dropdownColor: AppColors.surface,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                              items: statuses.entries.map((e) {
                                return DropdownMenuItem<String>(
                                  value: e.key,
                                  child: Text(e.value),
                                );
                              }).toList(),
                              onChanged: (String? newValue) {
                                if (newValue != null) {
                                  ref.read(transactionStatusProvider.notifier).state = newValue;
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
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
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: _buildEmptyState(),
                          ),
                        ],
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
                      
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface, // bg-neutral-900
                          borderRadius: BorderRadius.circular(16), // rounded-2xl
                          border: Border.all(color: AppColors.surface.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.background, // bg-neutral-800
                                borderRadius: BorderRadius.circular(12), // rounded-xl
                              ),
                              child: Icon(
                                isIncome ? Icons.south_east : Icons.north_east,
                                color: isIncome ? AppColors.primary : AppColors.secondary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.counterpartyName ?? t.sourcePlatform ?? 'Transaksi',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 14),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    DateFormat('dd MMM yyyy, HH:mm').format(t.transactionDate),
                                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${isIncome ? '+' : '-'}${currencyFormatter.format(t.amount)}',
                                  style: TextStyle(
                                    color: isIncome ? AppColors.primary : AppColors.secondary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                if (t.status == 'NEEDS_REVIEW') ...[
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.amber.withValues(alpha: 0.1),
                                      border: Border.all(color: Colors.amber.withValues(alpha: 0.2)),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'Perlu Review',
                                      style: TextStyle(
                                        color: Colors.amber,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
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
