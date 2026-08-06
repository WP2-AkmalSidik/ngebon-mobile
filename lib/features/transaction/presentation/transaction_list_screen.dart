import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_note/core/theme/app_colors.dart';
import 'package:money_note/shared/repositories/transaction_repository.dart';
import 'package:money_note/shared/models/transaction.dart';
import 'package:intl/intl.dart';
import 'package:money_note/shared/widgets/cycle_dropdown.dart';
import 'package:flutter/services.dart';
import 'package:money_note/shared/providers/cycle_provider.dart';
import 'package:money_note/features/dashboard/presentation/dashboard_screen.dart';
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
                      
                      return GestureDetector(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            useRootNavigator: true,
                            isScrollControlled: true,
                            backgroundColor: AppColors.background,
                            shape: const RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                            ),
                            builder: (context) => _EditTransactionModal(transaction: t),
                          );
                        },
                        child: Container(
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

class _EditTransactionModal extends ConsumerStatefulWidget {
  final Transaction transaction;

  const _EditTransactionModal({required this.transaction});

  @override
  ConsumerState<_EditTransactionModal> createState() => _EditTransactionModalState();
}

class _EditTransactionModalState extends ConsumerState<_EditTransactionModal> {
  late String _direction;
  late TextEditingController _amountController;
  late TextEditingController _counterpartyController;
  late TextEditingController _sourceController;
  late TextEditingController _refController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _direction = widget.transaction.direction;
    final initialFormattedAmount = NumberFormat.decimalPattern('id_ID').format(widget.transaction.amount.toInt());
    _amountController = TextEditingController(text: initialFormattedAmount);
    _counterpartyController = TextEditingController(text: widget.transaction.counterpartyName ?? '');
    _sourceController = TextEditingController(text: widget.transaction.sourcePlatform ?? '');
    _refController = TextEditingController(text: widget.transaction.referenceNumber ?? '');
  }

  @override
  void dispose() {
    _amountController.dispose();
    _counterpartyController.dispose();
    _sourceController.dispose();
    _refController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amountText = _amountController.text.replaceAll('.', '').replaceAll(',', '').trim();
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nominal transaksi harus lebih dari 0')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ref.read(transactionRepositoryProvider).updateTransaction(
        id: widget.transaction.id,
        direction: _direction,
        amount: amount,
        counterpartyName: _counterpartyController.text.trim().isEmpty ? null : _counterpartyController.text.trim(),
        sourcePlatform: _sourceController.text.trim().isEmpty ? null : _sourceController.text.trim(),
        referenceNumber: _refController.text.trim().isEmpty ? null : _refController.text.trim(),
      );

      ref.invalidate(transactionsProvider);
      ref.invalidate(summaryProvider);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaksi berhasil diperbarui')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui transaksi: $e')),
        );
      }
    }
  }

  Future<void> _delete() async {
    setState(() => _isLoading = true);

    try {
      await ref.read(transactionRepositoryProvider).deleteTransaction(widget.transaction.id);

      ref.invalidate(transactionsProvider);
      ref.invalidate(summaryProvider);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaksi berhasil dihapus')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus transaksi: $e')),
        );
      }
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Hapus Transaksi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Apakah Anda yakin ingin menghapus transaksi ini?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              _delete();
            },
            child: const Text('Hapus', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          left: 20,
          right: 20,
          top: 20,
        ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textSecondary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Edit Transaksi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Direction selector (Pemasukan / Pengeluaran)
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _direction = 'IN'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _direction == 'IN' ? AppColors.primary.withValues(alpha: 0.2) : AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _direction == 'IN' ? AppColors.primary : AppColors.surface,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Pemasukan (IN)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _direction == 'IN' ? AppColors.primary : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _direction = 'OUT'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _direction == 'OUT' ? AppColors.secondary.withValues(alpha: 0.2) : AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _direction == 'OUT' ? AppColors.secondary : AppColors.surface,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Pengeluaran (OUT)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _direction == 'OUT' ? AppColors.secondary : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Amount field
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                ThousandsFormatter(),
              ],
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Nominal (Rp)',
                labelStyle: const TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Counterparty field
            TextField(
              controller: _counterpartyController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Nama Pihak / Kontak',
                labelStyle: const TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Source Platform field
            TextField(
              controller: _sourceController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Sumber / Platform (e.g. BCA, Shopee)',
                labelStyle: const TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Reference Number field
            TextField(
              controller: _refController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Nomor Referensi',
                labelStyle: const TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Action buttons (Hapus & Simpan)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : _confirmDelete,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Hapus'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.black,
                            ),
                          )
                        : const Text(
                            'Simpan',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    ),
    );
  }
}

class ThousandsFormatter extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat.decimalPattern('id_ID');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    final cleanText = newValue.text.replaceAll('.', '').replaceAll(',', '');
    final number = int.tryParse(cleanText);
    if (number == null) {
      return oldValue;
    }

    final newText = _formatter.format(number);
    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
