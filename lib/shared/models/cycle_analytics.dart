class CycleAnalytics {
  final int cycleId;
  final DateTime startDate;
  final DateTime? endDate;
  final String status;
  final double initialBalance;
  final double? finalBalance;
  final double totalIn;
  final double totalOut;
  final double netBalance;
  final double currentBalance;
  final double trendIn;
  final double trendOut;

  CycleAnalytics({
    required this.cycleId,
    required this.startDate,
    this.endDate,
    required this.status,
    required this.initialBalance,
    this.finalBalance,
    required this.totalIn,
    required this.totalOut,
    required this.netBalance,
    required this.currentBalance,
    required this.trendIn,
    required this.trendOut,
  });

  factory CycleAnalytics.fromJson(Map<String, dynamic> json) {
    return CycleAnalytics(
      cycleId: json['cycle_id'],
      startDate: DateTime.parse(json['start_date']),
      endDate: json['end_date'] != null ? DateTime.parse(json['end_date']) : null,
      status: json['status'],
      initialBalance: (json['initial_balance'] as num).toDouble(),
      finalBalance: json['final_balance'] != null ? (json['final_balance'] as num).toDouble() : null,
      totalIn: (json['total_in'] as num).toDouble(),
      totalOut: (json['total_out'] as num).toDouble(),
      netBalance: (json['net_balance'] as num).toDouble(),
      currentBalance: (json['current_balance'] as num).toDouble(),
      trendIn: (json['trend_in'] as num).toDouble(),
      trendOut: (json['trend_out'] as num).toDouble(),
    );
  }
}
