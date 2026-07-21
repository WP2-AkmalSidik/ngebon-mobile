class Transaction {
  final int id;
  final int userId;
  final String direction; // IN / OUT
  final double amount;
  final String? sourcePlatform;
  final DateTime transactionDate;
  final String? counterpartyName;
  final String? referenceNumber;
  final String status; // CONFIRMED, NEEDS_REVIEW
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.userId,
    required this.direction,
    required this.amount,
    this.sourcePlatform,
    required this.transactionDate,
    this.counterpartyName,
    this.referenceNumber,
    required this.status,
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      userId: json['user_id'],
      direction: json['direction'],
      amount: (json['amount'] as num).toDouble(),
      sourcePlatform: json['source_platform'],
      transactionDate: DateTime.parse(json['transaction_date']),
      counterpartyName: json['counterparty_name'],
      referenceNumber: json['reference_number'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
