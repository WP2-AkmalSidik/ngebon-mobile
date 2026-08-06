import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:money_note/core/theme/app_colors.dart';
import 'package:money_note/shared/models/cashflow.dart';

class PieChartView extends StatefulWidget {
  final List<Cashflow> cashflows;
  final NumberFormat currencyFormatter;

  const PieChartView({
    super.key,
    required this.cashflows,
    required this.currencyFormatter,
  });

  @override
  State<PieChartView> createState() => _PieChartViewState();
}

class _PieChartViewState extends State<PieChartView> {
  int touchedSectionIndex = -1;

  @override
  Widget build(BuildContext context) {
    double totalIn = 0;
    double totalOut = 0;

    for (var c in widget.cashflows) {
      totalIn += c.totalIn;
      totalOut += c.totalOut;
    }

    final total = totalIn + totalOut;

    if (total == 0) {
      return const SizedBox(
        height: 210,
        child: Center(
          child: Text(
            'Belum ada transaksi di siklus ini',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ),
      );
    }

    final inPercent = (totalIn / total) * 100;
    final outPercent = (totalOut / total) * 100;

    return TweenAnimationBuilder<double>(
      key: ValueKey(totalIn + totalOut),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, progress, child) {
        final animInValue = (totalIn == 0 ? 0.001 : totalIn) * progress;
        final animOutValue = (totalOut == 0 ? 0.001 : totalOut) * progress;

        return SizedBox(
          height: 210,
          child: Row(
            children: [
              Expanded(
                flex: 6,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        pieTouchData: PieTouchData(
                          touchCallback: (FlTouchEvent event, pieTouchResponse) {
                            setState(() {
                              if (!event.isInterestedForInteractions ||
                                  pieTouchResponse == null ||
                                  pieTouchResponse.touchedSection == null) {
                                touchedSectionIndex = -1;
                                return;
                              }
                              touchedSectionIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                            });
                          },
                        ),
                        borderData: FlBorderData(show: false),
                        sectionsSpace: 4,
                        centerSpaceRadius: 42,
                        sections: [
                          PieChartSectionData(
                            color: AppColors.primary,
                            value: animInValue,
                            title: '${(inPercent * progress).toStringAsFixed(0)}%',
                            radius: touchedSectionIndex == 0 ? 34 : 28,
                            titleStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          PieChartSectionData(
                            color: AppColors.secondary,
                            value: animOutValue,
                            title: '${(outPercent * progress).toStringAsFixed(0)}%',
                            radius: touchedSectionIndex == 1 ? 34 : 28,
                            titleStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'TOTAL',
                          style: TextStyle(
                            fontSize: 9,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${widget.cashflows.length} HARI',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 5,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPieDetailCard(
                      color: AppColors.primary,
                      title: 'Total Masuk',
                      amount: widget.currencyFormatter.format(totalIn * progress),
                      percent: '${(inPercent * progress).toStringAsFixed(1)}%',
                    ),
                    const SizedBox(height: 12),
                    _buildPieDetailCard(
                      color: AppColors.secondary,
                      title: 'Total Keluar',
                      amount: widget.currencyFormatter.format(totalOut * progress),
                      percent: '${(outPercent * progress).toStringAsFixed(1)}%',
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPieDetailCard({
    required Color color,
    required String title,
    required String amount,
    required String percent,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
              ),
              const Spacer(),
              Text(
                percent,
                style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
