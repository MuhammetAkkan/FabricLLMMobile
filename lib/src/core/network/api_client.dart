import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/api_constants.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

class ApiClient {
  late final Dio _dio;
  final _storage = const FlutterSecureStorage();

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 60), // AI yanıt için daha uzun
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: 'auth_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
            print('🔑 Token attached: ${token.substring(0, 20)}...');
          } else {
            print('⚠️ No token found in storage!');
          }
          print('📤 REQUEST[${options.method}] => PATH: ${options.path}');
          print('📤 Headers: ${options.headers}');
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          print('❌ ERROR[${e.response?.statusCode}] => MESSAGE: ${e.message}');
          print('❌ Response Data: ${e.response?.data}');
          if (e.response?.statusCode == 401) {
            print('🔒 UNAUTHORIZED - Token geçersiz veya yok');
          }
          return handler.next(e);
        },
        onResponse: (response, handler) {
          print(
            '✅ RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}',
          );
          return handler.next(response);
        },
      ),
    );
  }

  Dio get dio => _dio;
}
