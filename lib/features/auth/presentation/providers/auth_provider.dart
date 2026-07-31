import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dio/dio.dart';
import 'package:money_note/core/network/api_client.dart';

part 'auth_provider.g.dart';

String? globalCachedToken;

@Riverpod(keepAlive: true)
class Auth extends _$Auth {
  final _storage = const FlutterSecureStorage();

  @override
  FutureOr<bool> build() async {
    final token = await _storage.read(key: 'jwt_token');
    globalCachedToken = token;
    return token != null;
  }

  Future<void> login(String phone, String password) async {
    state = const AsyncLoading();
    try {
      final dio = ref.read(apiClientProvider);
      final response = await dio.post('/auth/login', data: {
        'phone': phone,
        'password': password,
      });

      // Handle typical Go response structures (either flat or wrapped in data)
      final token = response.data['token'] ?? response.data['data']?['token'];

      if (token != null) {
        await _storage.write(key: 'jwt_token', value: token);
        globalCachedToken = token;
        state = const AsyncData(true);
      } else {
        throw Exception('Token tidak ditemukan dalam response');
      }
    } catch (e) {
      if (e is DioException) {
        state = AsyncError('DioError: ${e.response?.statusCode} - URL: ${e.requestOptions.uri}\nMessage: ${e.message}\nBody: ${e.response?.data}', StackTrace.current);
      } else {
        state = AsyncError(e, StackTrace.current);
      }
      rethrow;
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'jwt_token');
    globalCachedToken = null;
    state = const AsyncData(false);
  }
}
