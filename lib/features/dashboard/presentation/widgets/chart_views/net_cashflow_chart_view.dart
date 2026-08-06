import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:money_note/core/theme/app_colors.dart';
import 'package:money_note/shared/models/cashflow.dart';

class NetCashflowChartView extends StatelessWidget {
  final List<Cashflow> cashflows;
  final NumberFormat currencyFormatter;
  final ScrollController scrollController;

  const NetCashflowChartView({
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
    double maxAbsY = 0;
    for (var c in cashflows) {
      if (c.net.abs() > maxAbsY) maxAbsY = c.net.abs();
    }
    maxAbsY = maxAbsY == 0 ? 100000 : maxAbsY * 1.25;

    final barGroups = List.generate(cashflows.length, (index) {
      final c = cashflows[index];
      final isSurplus = c.net >= 0;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: c.net,
            color: isSurplus ? AppColors.primary : AppColors.secondary,
            width: 14,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    });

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
                final animatedGroups = barGroups.map((group) {
                  return group.copyWith(
                    barRods: group.barRods.map((rod) {
                      return rod.copyWith(toY: rod.toY * progress);
                    }).toList(),
                  );
                }).toList();

                return BarChart(
                  BarChartData(
                    minY: -maxAbsY,
                    maxY: maxAbsY,
                    alignment: BarChartAlignment.spaceAround,
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchTooltipData: BarTouchTooltipData(
                        fitInsideHorizontally: true,
                        fitInsideVertically: true,
                        getTooltipColor: (group) => AppColors.background.withValues(alpha: 0.95),
                        tooltipBorder: BorderSide(color: AppColors.surface.withValues(alpha: 0.8)),
                        tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final c = cashflows[groupIndex];
                          final isSurplus = c.net >= 0;
                          final label = isSurplus ? 'Surplus (+)' : 'Defisit (-)';
                          final color = isSurplus ? AppColors.primary : AppColors.secondary;

                          return BarTooltipItem(
                            '${c.date.day} ${_getMonthShort(c.date.month)}\n$label: ${currencyFormatter.format(c.net)}',
                            TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11),
                          );
                        },
                      ),
                    ),
                    titlesData: _buildTitlesData(),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (value) => FlLine(
                        color: value == 0 ? Colors.white.withValues(alpha: 0.3) : Colors.white.withValues(alpha: 0.04),
                        strokeWidth: value == 0 ? 1.5 : 1,
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    barGroups: animatedGroups,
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
}
