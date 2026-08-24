import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:money_note/core/network/api_client.dart';
import 'package:money_note/shared/models/user.dart';

part 'profile_repository.g.dart';

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) {
  return ProfileRepository(ref.watch(apiClientProvider));
}

class ProfileRepository {
  final Dio _dio;

  ProfileRepository(this._dio);

  Future<User> getMe() async {
    final response = await _dio.get('/api/me');
    final data = response.data['data'] ?? response.data;
    return User.fromJson(data);
  }

  Future<void> updateCutoff(int cutoffDate) async {
    await _dio.put('/api/me/cutoff', data: {
      'cutoff_date': cutoffDate,
    });
  }

  Future<void> closeCycle() async {
    await _dio.post('/api/cycles/close');
  }
}
