import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:money_note/core/theme/app_colors.dart';
import 'package:money_note/shared/models/cashflow.dart';

class LineChartView extends StatelessWidget {
  final List<Cashflow> cashflows;
  final NumberFormat currencyFormatter;
  final ScrollController scrollController;

  const LineChartView({
    super.key,
    required this.cashflows,
    required this.currencyFormatter,
    required this.scrollController,
  });

  String _getMonthShort(int month) {
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];
    return months[month];
  }

  @override
  Widget build(BuildContext context) {
    double currentBal = 0;
    final List<FlSpot> balanceSpots = [];
    final List<FlSpot> expenseSpots = [];

    for (int i = 0; i < cashflows.length; i++) {
      final c = cashflows[i];
      currentBal += c.net;
      balanceSpots.add(FlSpot(i.toDouble(), currentBal));
      expenseSpots.add(FlSpot(i.toDouble(), c.totalOut));
    }

    double minY = 0, maxY = 0;
    for (var s in balanceSpots) {
      if (s.y < minY) minY = s.y;
      if (s.y > maxY) maxY = s.y;
    }
    for (var s in expenseSpots) {
      if (s.y < minY) minY = s.y;
      if (s.y > maxY) maxY = s.y;
    }
    maxY = maxY == 0 ? 100000 : maxY * 1.15;
    minY = minY < 0 ? minY * 1.15 : 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final chartWidth = math.max(constraints.maxWidth, cashflows.length * 44.0);

        return SingleChildScrollView(
          controller: scrollController,
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: SizedBox(
            width: chartWidth,
            height: 210,
            child: TweenAnimationBuilder<double>(
              key: ValueKey(cashflows.length),
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, progress, child) {
                final animBalanceSpots = balanceSpots.map((s) => FlSpot(s.x, s.y * progress)).toList();
                final animExpenseSpots = expenseSpots.map((s) => FlSpot(s.x, s.y * progress)).toList();

                return LineChart(
                  LineChartData(
                    minX: 0,
                    maxX: (cashflows.length - 1).toDouble(),
                    minY: minY,
                    maxY: maxY,
                    lineTouchData: LineTouchData(
                      handleBuiltInTouches: true,
                      touchTooltipData: LineTouchTooltipData(
                        fitInsideHorizontally: true,
                        fitInsideVertically: true,
                        getTooltipColor: (spot) => AppColors.background.withValues(alpha: 0.95),
                        tooltipBorder: BorderSide(color: AppColors.surface.withValues(alpha: 0.8)),
                        tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        getTooltipItems: (touchedSpots) {
                          return touchedSpots.map((spot) {
                            final date = cashflows[spot.x.toInt()].date;
                            final isBalance = spot.barIndex == 0;
                            final label = isBalance ? 'Sisa Saldo' : 'Pengeluaran';
                            final color = isBalance ? AppColors.primary : AppColors.secondary;

                            return LineTooltipItem(
                              '${date.day} ${_getMonthShort(date.month)}\n$label: ${currencyFormatter.format(spot.y)}',
                              TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11),
                            );
                          }).toList();
                        },
                      ),
                    ),
                    titlesData: _buildTitlesData(),
                    gridData: _buildGridData(),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: animBalanceSpots,
                        isCurved: true,
                        curveSmoothness: 0.35,
                        color: AppColors.primary,
                        barWidth: 3.5,
                        isStrokeCapRound: true,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [AppColors.primary.withValues(alpha: 0.25), AppColors.primary.withValues(alpha: 0.0)],
                          ),
                        ),
                      ),
                      LineChartBarData(
                        spots: animExpenseSpots,
                        isCurved: true,
                        curveSmoothness: 0.35,
                        color: AppColors.secondary,
                        barWidth: 2.5,
                        isStrokeCapRound: true,
                        dotData: const FlDotData(show: true),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [AppColors.secondary.withValues(alpha: 0.15), AppColors.secondary.withValues(alpha: 0.0)],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  FlTitlesData _buildTitlesData() {
    return FlTitlesData(
      show: true,
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 26,
          getTitlesWidget: (value, meta) {
            final index = value.toInt();
            if (index < 0 || index >= cashflows.length) return const SizedBox();

            final date = cashflows[index].date;
            return SideTitleWidget(
              meta: meta,
              space: 6,
              child: Text(
                '${date.day}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            );
          },
        ),
      ),
      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    );
  }

  FlGridData _buildGridData() {
    return FlGridData(
      show: true,
      drawVerticalLine: false,
      getDrawingHorizontalLine: (value) => FlLine(
        color: Colors.white.withValues(alpha: 0.04),
        strokeWidth: 1,
      ),
    );
  }
}
