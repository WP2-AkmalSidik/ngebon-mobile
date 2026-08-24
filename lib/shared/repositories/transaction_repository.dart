import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:money_note/core/network/api_client.dart';
import 'package:money_note/shared/models/transaction.dart';

part 'transaction_repository.g.dart';

@Riverpod(keepAlive: true)
TransactionRepository transactionRepository(Ref ref) {
  return TransactionRepository(ref.watch(apiClientProvider));
}

class TransactionRepository {
  final Dio _dio;

  TransactionRepository(this._dio);

  Future<List<Transaction>> getTransactions({int? cycleId, String status = 'ALL'}) async {
    final response = await _dio.get('/api/transactions', queryParameters: {
      if (cycleId != null) 'cycle_id': cycleId,
      'status': status,
    });
    
    final List data = response.data is List ? response.data : (response.data['data'] ?? []);
    return data.map((json) => Transaction.fromJson(json)).toList();
  }

  Future<Transaction> updateTransaction({
    required int id,
    required String direction,
    required double amount,
    String? sourcePlatform,
    String? counterpartyName,
    String? referenceNumber,
    DateTime? transactionDate,
  }) async {
    final response = await _dio.put('/api/transactions/$id', data: {
      'direction': direction,
      'amount': amount.toInt(),
      'source_platform': sourcePlatform,
      'counterparty_name': counterpartyName,
      'reference_number': referenceNumber,
      if (transactionDate != null) 'transaction_date': transactionDate.toIso8601String(),
    });

    return Transaction.fromJson(response.data);
  }

  Future<void> deleteTransaction(int id) async {
    await _dio.delete('/api/transactions/$id');
  }
}
