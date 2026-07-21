class Summary {
  final double income;
  final double expense;
  final DateTime startDate;
  final DateTime endDate;

  Summary({
    required this.income,
    required this.expense,
    required this.startDate,
    required this.endDate,
  });

  factory Summary.fromJson(Map<String, dynamic> json) {
    return Summary(
      income: (json['in'] as num).toDouble(),
      expense: (json['out'] as num).toDouble(),
      startDate: DateTime.parse(json['start']),
      endDate: DateTime.parse(json['end']),
    );
  }
}
