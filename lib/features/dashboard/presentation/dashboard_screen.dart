import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_note/core/theme/app_colors.dart';
import 'package:money_note/shared/repositories/analytics_repository.dart';
import 'package:money_note/shared/providers/profile_provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import 'package:money_note/shared/models/cashflow.dart';

final summaryProvider = FutureProvider((ref) async {
  final timer = Timer(const Duration(seconds: 30), () {
    ref.invalidateSelf();
  });
  ref.onDispose(timer.cancel);
  return ref.read(analyticsRepositoryProvider).getSummary();
});

final cashflowProvider = FutureProvider<List<Cashflow>>((ref) async {
  return ref.read(analyticsRepositoryProvider).getDailyCashflow(cycle: 0);
});

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _getMonthShort(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    if (month < 1 || month > 12) return '';
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryState = ref.watch(summaryProvider);
    final cashflowState = ref.watch(cashflowProvider);
    final currencyFormatter = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(summaryProvider);
            ref.invalidate(cashflowProvider);
            try {
              await Future.wait([
                ref.read(summaryProvider.future),
                ref.read(cashflowProvider.future),
              ]);
            } catch (_) {}
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SELAMAT DATANG',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textSecondary,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ref.watch(profileProvider).when(
                          data: (user) => Text(
                            'Halo, ${user.name}!',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          loading: () => const Text(
                            'Halo, ...',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          error: (_, __) => const Text(
                            'Halo!',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.notifications),
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Content
                summaryState.when(
                  data: (data) {
                    final balance = data.income - data.expense;
                    // Format date (1 Jul - 31 Jul)
                    final startDay = data.startDate.day;
                    final startMonth = _getMonthShort(data.startDate.month);
                    final endDay = data.endDate.day;
                    final endMonth = _getMonthShort(data.endDate.month);
                    final dateRangeText = "$startDay $startMonth - $endDay $endMonth";
                    
                    return Column(
                      children: [
                        // Balance Card
                        Container(
                          padding: const EdgeInsets.all(24),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: AppColors.surface.withValues(alpha: 0.5)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Net Balance',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.transparent,
                                      border: Border.all(color: AppColors.textSecondary.withValues(alpha: 0.3)),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Siklus: $dateRangeText',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  const Icon(Icons.account_balance_wallet_outlined, color: AppColors.primary),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                currencyFormatter.format(balance),
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: balance >= 0 ? AppColors.primary : AppColors.secondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Income / Expense row
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Pemasukan',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        const Icon(Icons.arrow_outward, color: AppColors.primary, size: 16),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      currencyFormatter.format(data.income),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Pengeluaran',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        const Icon(Icons.arrow_outward, color: AppColors.secondary, size: 16),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      currencyFormatter.format(data.expense),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        
                        // Cash Flow Chart Card
                        Container(
                          padding: const EdgeInsets.all(24),
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Daily Trend',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 32),
                              SizedBox(
                                height: 200,
                                child: cashflowState.when(
                                  data: (cashflows) {
                                    if (cashflows.isEmpty) {
                                      return const Center(child: Text('Belum ada data di siklus ini', style: TextStyle(color: AppColors.textSecondary)));
                                    }

                                    double maxAbsY = 0;
                                    for (var c in cashflows) {
                                      if (c.net.abs() > maxAbsY) maxAbsY = c.net.abs();
                                    }
                                    if (maxAbsY == 0) maxAbsY = 10000;

                                    return LineChart(
                                      LineChartData(
                                        minX: 0,
                                        maxX: (cashflows.length - 1).toDouble(),
                                        minY: -maxAbsY * 1.2,
                                        maxY: maxAbsY * 1.2,
                                        lineTouchData: LineTouchData(
                                          touchTooltipData: LineTouchTooltipData(
                                            getTooltipItems: (touchedSpots) {
                                              return touchedSpots.map((spot) {
                                                final date = cashflows[spot.x.toInt()].date;
                                                return LineTooltipItem(
                                                  '${date.day} ${_getMonthShort(date.month)}\n${currencyFormatter.format(spot.y)}',
                                                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                                );
                                              }).toList();
                                            },
                                          ),
                                        ),
                                        titlesData: FlTitlesData(
                                          show: true,
                                          bottomTitles: AxisTitles(
                                            sideTitles: SideTitles(
                                              showTitles: true,
                                              getTitlesWidget: (value, meta) {
                                                final index = value.toInt();
                                                if (index < 0 || index >= cashflows.length) return const SizedBox();
                                                // Tampilkan tanggal dengan jarak agar tidak tumpang tindih
                                                if (cashflows.length > 7 && index % 3 != 0 && index != cashflows.length - 1) return const SizedBox();
                                                
                                                final date = cashflows[index].date;
                                                return SideTitleWidget(
                                                  meta: meta, 
                                                  child: Text(
                                                    '${date.day}', 
                                                    style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold, fontSize: 10)
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                        ),
                                        gridData: FlGridData(
                                          show: true,
                                          drawVerticalLine: false,
                                          getDrawingHorizontalLine: (value) => FlLine(
                                            color: AppColors.textSecondary.withValues(alpha: 0.1),
                                            strokeWidth: 1,
                                          ),
                                          getDrawingVerticalLine: (value) => FlLine(
                                            color: AppColors.textSecondary.withValues(alpha: 0.1),
                                            strokeWidth: 1,
                                          ),
                                        ),
                                        borderData: FlBorderData(show: false),
                                        lineBarsData: [
                                          LineChartBarData(
                                            spots: cashflows.asMap().entries.map((entry) {
                                              return FlSpot(entry.key.toDouble(), entry.value.net);
                                            }).toList(),
                                            isCurved: true,
                                            color: AppColors.primary,
                                            barWidth: 3,
                                            isStrokeCapRound: true,
                                            dotData: const FlDotData(show: true),
                                            belowBarData: BarAreaData(
                                              show: true,
                                              color: AppColors.primary.withValues(alpha: 0.2),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                  loading: () => const Center(child: CircularProgressIndicator()),
                                  error: (err, _) => const Center(child: Text('Gagal memuat tren', style: TextStyle(color: AppColors.error))),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('Error: $err', style: const TextStyle(color: AppColors.error))),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
