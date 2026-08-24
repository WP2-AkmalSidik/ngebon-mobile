import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_note/core/theme/app_colors.dart';
import 'package:money_note/features/transaction/presentation/providers/transaction_providers.dart';
import 'package:money_note/features/transaction/presentation/widgets/edit_transaction_modal.dart';
import 'package:money_note/features/transaction/presentation/widgets/transaction_item_card.dart';
import 'package:money_note/shared/providers/cycle_provider.dart';
import 'package:money_note/shared/widgets/cycle_dropdown.dart';
import 'package:url_launcher/url_launcher.dart';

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
                      const Expanded(
                        child: CycleDropdown(isExpanded: true),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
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
                                  ref.read(transactionStatusProvider.notifier).setStatus(newValue);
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
                        return TransactionItemCard(
                          transaction: t,
                          onTap: () => EditTransactionModal.show(context, t),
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
