import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:money_note/core/theme/app_colors.dart';
import 'package:money_note/shared/models/cashflow.dart';

class BarChartView extends StatefulWidget {
  final List<Cashflow> cashflows;
  final NumberFormat currencyFormatter;
  final ScrollController scrollController;

  const BarChartView({
    super.key,
    required this.cashflows,
    required this.currencyFormatter,
    required this.scrollController,
  });

  @override
  State<BarChartView> createState() => _BarChartViewState();
}

class _BarChartViewState extends State<BarChartView> {
  int? touchedGroupIndex;

  String _getMonthShort(int month) {
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];
    return months[month];
  }

  @override
  Widget build(BuildContext context) {
    double maxY = 0;
    for (var c in widget.cashflows) {
      if (c.totalIn > maxY) maxY = c.totalIn;
      if (c.totalOut > maxY) maxY = c.totalOut;
    }
    maxY = maxY == 0 ? 100000 : maxY * 1.2;

    final barGroups = List.generate(widget.cashflows.length, (index) {
      final c = widget.cashflows[index];
      final isTouched = index == touchedGroupIndex;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: c.totalIn,
            color: AppColors.primary,
            width: 12,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
          BarChartRodData(
            toY: c.totalOut,
            color: AppColors.secondary,
            width: 12,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ],
        showingTooltipIndicators: isTouched ? [0, 1] : [],
      );
    });

    return LayoutBuilder(
      builder: (context, constraints) {
        final chartWidth = math.max(constraints.maxWidth, widget.cashflows.length * 44.0);

        return SingleChildScrollView(
          controller: widget.scrollController,
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: SizedBox(
            width: chartWidth,
            height: 210,
            child: TweenAnimationBuilder<double>(
              key: ValueKey(widget.cashflows.length),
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
                    maxY: maxY,
                    alignment: BarChartAlignment.spaceAround,
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchExtraThreshold: const EdgeInsets.all(16),
                      touchCallback: (FlTouchEvent event, barTouchResponse) {
                        setState(() {
                          if (!event.isInterestedForInteractions || barTouchResponse?.spot == null) {
                            touchedGroupIndex = -1;
                            return;
                          }
                          touchedGroupIndex = barTouchResponse!.spot!.touchedBarGroupIndex;
                        });
                      },
                      touchTooltipData: BarTouchTooltipData(
                        fitInsideHorizontally: true,
                        fitInsideVertically: true,
                        getTooltipColor: (group) => AppColors.background.withValues(alpha: 0.95),
                        tooltipBorder: BorderSide(color: AppColors.surface.withValues(alpha: 0.8)),
                        tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final c = widget.cashflows[groupIndex];
                          final isIncome = rodIndex == 0;
                          final label = isIncome ? 'Pemasukan' : 'Pengeluaran';
                          final color = isIncome ? AppColors.primary : AppColors.secondary;
                          final amount = isIncome ? c.totalIn : c.totalOut;

                          return BarTooltipItem(
                            rodIndex == 0
                                ? '${c.date.day} ${_getMonthShort(c.date.month)}\n$label: ${widget.currencyFormatter.format(amount)}'
                                : '$label: ${widget.currencyFormatter.format(amount)}',
                            TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11),
                          );
                        },
                      ),
                    ),
                    titlesData: _buildTitlesData(),
                    gridData: _buildGridData(),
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
            if (index < 0 || index >= widget.cashflows.length) return const SizedBox();

            final date = widget.cashflows[index].date;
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
