import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:money_note/core/theme/app_colors.dart';
import 'package:money_note/features/dashboard/presentation/widgets/chart_views/bar_chart_view.dart';
import 'package:money_note/features/dashboard/presentation/widgets/chart_views/line_chart_view.dart';
import 'package:money_note/features/dashboard/presentation/widgets/chart_views/net_cashflow_chart_view.dart';
import 'package:money_note/features/dashboard/presentation/widgets/chart_views/pie_chart_view.dart';
import 'package:money_note/shared/models/cashflow.dart';

class FinancialTrendChart extends ConsumerStatefulWidget {
  final AsyncValue<List<Cashflow>> cashflowState;

  const FinancialTrendChart({super.key, required this.cashflowState});

  @override
  ConsumerState<FinancialTrendChart> createState() => _FinancialTrendChartState();
}

class _FinancialTrendChartState extends ConsumerState<FinancialTrendChart> {
  int _selectedMode = 0; // 0: Pie (Utama), 1: Batang, 2: Kurva, 3: Surplus/Defisit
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

                switch (_selectedMode) {
                  case 0:
                    return PieChartView(cashflows: cashflows, currencyFormatter: currencyFormatter);
                  case 1:
                    return BarChartView(cashflows: cashflows, currencyFormatter: currencyFormatter, scrollController: _scrollController);
                  case 2:
                    return LineChartView(cashflows: cashflows, currencyFormatter: currencyFormatter, scrollController: _scrollController);
                  case 3:
                  default:
                    return NetCashflowChartView(cashflows: cashflows, currencyFormatter: currencyFormatter, scrollController: _scrollController);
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
}
