import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_note/core/theme/app_colors.dart';
import 'package:money_note/shared/repositories/analytics_repository.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

final cycleAnalyticsProvider = FutureProvider.autoDispose((ref) async {
  final timer = Timer(const Duration(seconds: 30), () {
    if (ref.exists(cycleAnalyticsProvider)) {
      ref.invalidateSelf();
    }
  });
  ref.onDispose(timer.cancel);
  return ref.read(analyticsRepositoryProvider).getCycleAnalytics();
});

final cashflowProvider = FutureProvider.autoDispose((ref) async {
  final timer = Timer(const Duration(seconds: 30), () {
    if (ref.exists(cashflowProvider)) {
      ref.invalidateSelf();
    }
  });
  ref.onDispose(timer.cancel);
  return ref.read(analyticsRepositoryProvider).getDailyCashflow();
});

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsState = ref.watch(cycleAnalyticsProvider);
    final cashflowState = ref.watch(cashflowProvider);

    final currencyFormatter = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(cycleAnalyticsProvider);
            ref.invalidate(cashflowProvider);
            try {
              await ref.read(cycleAnalyticsProvider.future);
              await ref.read(cashflowProvider.future);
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
                      Text(
                        'SELAMAT DATANG',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Halo, Pengguna!', // Hardcoded for now
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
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
              
              // Balance Card
              analyticsState.when(
                data: (data) => Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'SISA SALDO SIKLUS INI',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondary,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        currencyFormatter.format(data.currentBalance),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Aliran dana terkontrol sehat',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Text('Error: $err', style: const TextStyle(color: AppColors.error)),
              ),
              const SizedBox(height: 16),
              
              // Income / Expense row
              analyticsState.when(
                data: (data) => Row(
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
                                  'PEMASUKAN',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textSecondary,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.arrow_outward, color: AppColors.primary, size: 16),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              currencyFormatter.format(data.totalIn),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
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
                                  'PENGELUARAN',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textSecondary,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary.withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.arrow_downward, color: AppColors.secondary, size: 16),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              currencyFormatter.format(data.totalOut),
                              style: const TextStyle(
                                color: AppColors.secondary,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                loading: () => const SizedBox(),
                error: (err, _) => const SizedBox(),
              ),
              const SizedBox(height: 16),
              
              // Chart Card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ESTIMASI PERKEMBANGAN SIKLUS',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        analyticsState.when(
                          data: (data) => Text(
                            currencyFormatter.format(data.currentBalance),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.blueAccent,
                            ),
                          ),
                          loading: () => const SizedBox(),
                          error: (e, _) => const SizedBox(),
                        ),
                        analyticsState.when(
                          data: (data) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.trending_up, color: AppColors.primary, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  '+${data.trendIn}% Trend',
                                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          loading: () => const SizedBox(),
                          error: (e, _) => const SizedBox(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    
                    // Chart
                    SizedBox(
                      height: 150,
                      child: cashflowState.when(
                        data: (cashflowList) {
                          if (cashflowList.isEmpty) {
                            return const Center(child: Text('Belum ada data'));
                          }
                          
                          // Convert cashflow to FlSpot
                          final spots = cashflowList.asMap().entries.map((e) {
                            return FlSpot(e.key.toDouble(), e.value.net);
                          }).toList();
                          
                          return LineChart(
                            LineChartData(
                              gridData: const FlGridData(show: false),
                              titlesData: const FlTitlesData(show: false),
                              borderData: FlBorderData(show: false),
                              lineBarsData: [
                                LineChartBarData(
                                  spots: spots,
                                  isCurved: true,
                                  color: Colors.blueAccent,
                                  barWidth: 3,
                                  isStrokeCapRound: true,
                                  dotData: const FlDotData(show: false),
                                  belowBarData: BarAreaData(
                                    show: true,
                                    color: Colors.blueAccent.withValues(alpha: 0.2),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (err, _) => const Center(child: Text('Gagal memuat chart')),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Footer
                    analyticsState.when(
                      data: (data) => Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Mulai Siklus (${DateFormat('yyyy-MM-dd').format(data.startDate)})',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                          ),
                          const Text(
                            'Aktif',
                            style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 10),
                          ),
                          Text(
                            data.endDate != null ? 'Cutoff (${DateFormat('yyyy-MM-dd').format(data.endDate!)})' : 'Cutoff (-)',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
                          ),
                        ],
                      ),
                      loading: () => const SizedBox(),
                      error: (e, _) => const SizedBox(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
