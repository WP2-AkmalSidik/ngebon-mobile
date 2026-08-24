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
    return token != null && token.isNotEmpty;
  }

  Future<bool> verifyAuth() async {
    final token = await _storage.read(key: 'jwt_token');
    if (token == null || token.isEmpty) {
      globalCachedToken = null;
      state = const AsyncData(false);
      return false;
    }

    globalCachedToken = token;

    try {
      final dio = ref.read(apiClientProvider);
      final response = await dio.get('/api/profile');
      if (response.statusCode == 200) {
        state = const AsyncData(true);
        return true;
      } else {
        await logout();
        return false;
      }
    } catch (e) {
      if (e is DioException && (e.response?.statusCode == 401 || e.response?.statusCode == 403)) {
        await logout();
        return false;
      }
      // If network error/offline, retain authentication if token exists in storage
      state = const AsyncData(true);
      return true;
    }
  }

  Future<void> login(String phone, String password) async {
    state = const AsyncLoading();
    try {
      final dio = ref.read(apiClientProvider);
      final response = await dio.post('/auth/login', data: {
        'phone': phone,
        'password': password,
      });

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
