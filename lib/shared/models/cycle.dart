import 'package:equatable/equatable.dart';

class Cycle extends Equatable {
  final int id;
  final DateTime startDate;
  final DateTime? endDate;
  final int initialBalance;
  final int? finalBalance;
  final String status;

  const Cycle({
    required this.id,
    required this.startDate,
    this.endDate,
    required this.initialBalance,
    this.finalBalance,
    required this.status,
  });

  factory Cycle.fromJson(Map<String, dynamic> json) {
    return Cycle(
      id: json['id'] as int? ?? 0,
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'])
          : DateTime.now(),
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'])
          : null,
      initialBalance: json['initial_balance'] as int? ?? 0,
      finalBalance: json['final_balance'] as int?,
      status: json['status'] as String? ?? 'ACTIVE',
    );
  }

  @override
  List<Object?> get props => [id, startDate, endDate, initialBalance, finalBalance, status];
}
