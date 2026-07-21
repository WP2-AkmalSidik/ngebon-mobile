import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:money_note/core/network/api_client.dart';
import 'package:money_note/shared/models/transaction.dart';

part 'transaction_repository.g.dart';

@riverpod
TransactionRepository transactionRepository(Ref ref) {
  return TransactionRepository(ref.watch(apiClientProvider));
}

class TransactionRepository {
  final Dio _dio;

  TransactionRepository(this._dio);

  Future<List<Transaction>> getTransactions({int cycle = 0, String status = 'ALL'}) async {
    final response = await _dio.get('/api/transactions', queryParameters: {
      'cycle': cycle,
      'status': status,
    });
    
    final List data = response.data is List ? response.data : (response.data['data'] ?? []);
    return data.map((json) => Transaction.fromJson(json)).toList();
  }
}
