import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:money_note/core/network/api_client.dart';

part 'profile_repository.g.dart';

@riverpod
ProfileRepository profileRepository(Ref ref) {
  return ProfileRepository(ref.watch(apiClientProvider));
}

class ProfileRepository {
  final Dio _dio;

  ProfileRepository(this._dio);

  Future<void> updateCutoff(int cutoffDate) async {
    await _dio.put('/api/me/cutoff', data: {
      'cutoff_date': cutoffDate,
    });
  }
}
