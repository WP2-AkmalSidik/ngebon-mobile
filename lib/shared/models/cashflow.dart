class Cashflow {
  final DateTime date;
  final double totalIn;
  final double totalOut;
  final double net;

  Cashflow({
    required this.date,
    required this.totalIn,
    required this.totalOut,
    required this.net,
  });

  factory Cashflow.fromJson(Map<String, dynamic> json) {
    return Cashflow(
      date: DateTime.parse(json['date']),
      totalIn: (json['total_in'] as num).toDouble(),
      totalOut: (json['total_out'] as num).toDouble(),
      net: (json['net'] as num).toDouble(),
    );
  }
}
