import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:money_note/core/network/api_client.dart';
import 'package:money_note/shared/models/cycle.dart';

part 'cycle_repository.g.dart';

@Riverpod(keepAlive: true)
CycleRepository cycleRepository(Ref ref) {
  return CycleRepository(ref.watch(apiClientProvider));
}

class CycleRepository {
  final Dio _dio;

  CycleRepository(this._dio);

  Future<List<Cycle>> getCycles() async {
    final response = await _dio.get('/api/cycles');
    final List data = response.data is List ? response.data : (response.data['data'] ?? []);
    return data.map((json) => Cycle.fromJson(json)).toList();
  }
}
