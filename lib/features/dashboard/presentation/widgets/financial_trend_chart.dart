import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:money_note/core/theme/app_colors.dart';
import 'package:money_note/shared/models/cashflow.dart';

class FinancialTrendChart extends ConsumerStatefulWidget {
  final AsyncValue<List<Cashflow>> cashflowState;

  const FinancialTrendChart({super.key, required this.cashflowState});

  @override
  ConsumerState<FinancialTrendChart> createState() => _FinancialTrendChartState();
}

class _FinancialTrendChartState extends ConsumerState<FinancialTrendChart> {
  int _selectedMode = 0; // 0: Pie (Utama), 1: Batang, 2: Kurva, 3: Surplus/Defisit
  int? touchedGroupIndex;
  int touchedSectionIndex = -1;
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  String _getMonthShort(int month) {
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Ags', 'Sep', 'Okt', 'Nov', 'Des'];
    return months[month];
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

    return Container(
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.surface.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Mode Switcher
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Grafik Keuangan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _selectedMode == 0
                          ? 'Proporsi Pemasukan vs Pengeluaran'
                          : _selectedMode == 1
                              ? 'Batang Masuk vs Keluar'
                              : _selectedMode == 2
                                  ? 'Tren Kurva Kumulatif'
                                  : 'Surplus / Defisit Harian',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Segmented Mode Selector (Pie = Mode 0 Default)
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: AppColors.background.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.surface),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildModeTab(0, Icons.pie_chart),
                    _buildModeTab(1, Icons.bar_chart),
                    _buildModeTab(2, Icons.show_chart),
                    _buildModeTab(3, Icons.swap_vert),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Chart Animated Switcher
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: widget.cashflowState.when(
              data: (cashflows) {
                if (cashflows.isEmpty) {
                  return const SizedBox(
                    height: 210,
                    child: Center(
                      child: Text(
                        'Belum ada data transaksi pada siklus ini',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ),
                  );
                }

                if (_selectedMode != 0) {
                  _scrollToEnd();
                }

                if (_selectedMode == 0) {
                  return _buildPieChart(cashflows, currencyFormatter);
                } else if (_selectedMode == 1) {
                  return _buildBarChart(cashflows, currencyFormatter);
                } else if (_selectedMode == 2) {
                  return _buildLineChart(cashflows, currencyFormatter);
                } else {
                  return _buildNetCashflowChart(cashflows, currencyFormatter);
                }
              },
              loading: () => const SizedBox(height: 210, child: Center(child: CircularProgressIndicator())),
              error: (err, _) => const SizedBox(height: 210, child: Center(child: Text('Gagal memuat grafik', style: TextStyle(color: AppColors.error)))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeTab(int mode, IconData icon) {
    final isSelected = _selectedMode == mode;
    return GestureDetector(
      onTap: () => setState(() => _selectedMode = mode),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(
          icon,
          size: 14,
          color: isSelected ? Colors.black : AppColors.textSecondary,
        ),
      ),
    );
  }

  // 0. Pie / Donut Chart (Proporsi Pemasukan vs Pengeluaran - DEFAULT UTAMA)
  Widget _buildPieChart(List<Cashflow> cashflows, NumberFormat currencyFormatter) {
    double totalIn = 0;
    double totalOut = 0;

    for (var c in cashflows) {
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
              // Animated Donut Chart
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
                          '${cashflows.length} HARI',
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

              // Details List Side
              Expanded(
                flex: 5,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPieDetailCard(
                      color: AppColors.primary,
                      title: 'Total Masuk',
                      amount: currencyFormatter.format(totalIn * progress),
                      percent: '${(inPercent * progress).toStringAsFixed(1)}%',
                    ),
                    const SizedBox(height: 12),
                    _buildPieDetailCard(
                      color: AppColors.secondary,
                      title: 'Total Keluar',
                      amount: currencyFormatter.format(totalOut * progress),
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

  // 1. Grouped Bar Chart (Batang Berdampingan)
  Widget _buildBarChart(List<Cashflow> cashflows, NumberFormat currencyFormatter) {
    double maxY = 0;
    for (var c in cashflows) {
      if (c.totalIn > maxY) maxY = c.totalIn;
      if (c.totalOut > maxY) maxY = c.totalOut;
    }
    maxY = maxY == 0 ? 100000 : maxY * 1.2;

    final barGroups = List.generate(cashflows.length, (index) {
      final c = cashflows[index];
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
        final chartWidth = math.max(constraints.maxWidth, cashflows.length * 44.0);

        return SingleChildScrollView(
          controller: _scrollController,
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
                          final c = cashflows[groupIndex];
                          final isIncome = rodIndex == 0;
                          final label = isIncome ? 'Pemasukan' : 'Pengeluaran';
                          final color = isIncome ? AppColors.primary : AppColors.secondary;
                          final amount = isIncome ? c.totalIn : c.totalOut;

                          return BarTooltipItem(
                            rodIndex == 0
                                ? '${c.date.day} ${_getMonthShort(c.date.month)}\n$label: ${currencyFormatter.format(amount)}'
                                : '$label: ${currencyFormatter.format(amount)}',
                            TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11),
                          );
                        },
                      ),
                    ),
                    titlesData: _buildTitlesData(cashflows),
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

  // 2. Smooth Line Area Chart (Tren Kurva)
  Widget _buildLineChart(List<Cashflow> cashflows, NumberFormat currencyFormatter) {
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
          controller: _scrollController,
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
                    titlesData: _buildTitlesData(cashflows),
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

  // 3. Surplus / Defisit Harian (Net Profit / Loss Bar Chart)
  Widget _buildNetCashflowChart(List<Cashflow> cashflows, NumberFormat currencyFormatter) {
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
          controller: _scrollController,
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
                    titlesData: _buildTitlesData(cashflows),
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

  FlTitlesData _buildTitlesData(List<Cashflow> cashflows) {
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
