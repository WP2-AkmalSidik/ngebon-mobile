import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:money_note/core/constants/app_colors.dart';
import 'package:money_note/features/dashboard/presentation/providers/dashboard_provider.dart';

class ReportScreen extends ConsumerWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardSummaryProvider);
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Keuangan'),
      ),
      body: summary.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildReportCard(
                  context,
                  'Total Pemasukan',
                  summary.totalIncome,
                  AppColors.income,
                  Icons.arrow_downward,
                  formatter,
                ),
                const SizedBox(height: 16),
                _buildReportCard(
                  context,
                  'Total Pengeluaran',
                  summary.totalExpense,
                  AppColors.expense,
                  Icons.arrow_upward,
                  formatter,
                ),
                const SizedBox(height: 16),
                _buildReportCard(
                  context,
                  'Selisih (Net)',
                  summary.totalBalance,
                  summary.totalBalance >= 0 ? AppColors.primary : AppColors.expense,
                  Icons.account_balance,
                  formatter,
                ),
              ],
            ),
    );
  }

  Widget _buildReportCard(BuildContext context, String title, double amount, Color color, IconData icon, NumberFormat formatter) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text(
                    formatter.format(amount),
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
