import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/result.dart';
import 'models/auth_models.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.read(apiClientProvider).dio);
});

class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  /// POST /api/Authentication/login
  /// Kullanıcı girişi yapar ve JWT token döner
  Future<Result<LoginResponse>> login(
    String emailOrUserName,
    String password,
  ) async {
    try {
      print('🔐 Login attempt for: $emailOrUserName');
      final request = LoginRequest(
        emailOrUserName: emailOrUserName,
        password: password,
      );

      final response = await _dio.post(
        ApiConstants.login,
        data: request.toJson(),
      );

      print('✅ Login response status: ${response.statusCode}');
      print('📦 Login response data: ${response.data}');

      final responseData = response.data;

      // Null ve type check
      if (responseData == null || responseData is! Map) {
        return Result(isSuccess: false, error: 'Geçersiz sunucu yanıtı');
      }

      // Backend response format: {data: {...}, error: null}
      if (responseData['data'] != null && responseData['error'] == null) {
        return Result(
          isSuccess: true,
          value: LoginResponse.fromJson(responseData['data']),
        );
      }

      // Format 2: {isSuccess: true, value: {...}}
      if (responseData['isSuccess'] == true && responseData['value'] != null) {
        return Result(
          isSuccess: true,
          value: LoginResponse.fromJson(responseData['value']),
        );
      }

      // Hata durumu
      return Result(
        isSuccess: false,
        error: responseData['error']?.toString() ?? 'Giriş başarısız',
      );
    } on DioException catch (e) {
      print('❌ DioException during login:');
      print('   Type: ${e.type}');
      print('   Message: ${e.message}');
      print('   Status Code: ${e.response?.statusCode}');
      print('   Response Data: ${e.response?.data}');

      if (e.response != null && e.response!.data is Map) {
        final errorData = e.response!.data as Map;
        return Result(
          isSuccess: false,
          error: errorData['error']?.toString() ?? e.message ?? 'Giriş hatası',
        );
      }
      return Result(isSuccess: false, error: e.message ?? 'Ağ hatası');
    } catch (e) {
      print('❌ Unexpected error during login: $e');
      return Result(isSuccess: false, error: e.toString());
    }
  }

  /// POST /api/Authentication/register
  /// Yeni kullanıcı kaydı oluşturur
  Future<Result<RegisterResponse>> register(
    String userName,
    String email,
    String password,
  ) async {
    try {
      print('📝 Register attempt for: $userName');
      final request = RegisterRequest(
        userName: userName,
        email: email,
        password: password,
      );

      final response = await _dio.post(
        ApiConstants.register,
        data: request.toJson(),
      );

      print('✅ Register response status: ${response.statusCode}');
      print('📦 Register response data: ${response.data}');

      final resultData = response.data;

      // Null ve type check
      if (resultData == null || resultData is! Map) {
        return Result(isSuccess: false, error: 'Geçersiz sunucu yanıtı');
      }

      // Format 1: {data: {...}, error: null}
      if (resultData['data'] != null && resultData['error'] == null) {
        return Result(
          isSuccess: true,
          value: RegisterResponse.fromJson(resultData['data']),
        );
      }

      // Format 2: {isSuccess: true, value: {...}}
      if (resultData['isSuccess'] == true && resultData['value'] != null) {
        return Result(
          isSuccess: true,
          value: RegisterResponse.fromJson(resultData['value']),
          message: resultData['message']?.toString(),
        );
      }

      // Hata durumu
      return Result(
        isSuccess: false,
        error: resultData['error']?.toString() ?? 'Kayıt başarısız',
      );
    } on DioException catch (e) {
      print('❌ DioException during register:');
      print('   Type: ${e.type}');
      print('   Message: ${e.message}');
      print('   Status Code: ${e.response?.statusCode}');
      print('   Response Data: ${e.response?.data}');

      if (e.response != null && e.response!.data is Map) {
        final errorData = e.response!.data as Map;
        return Result(
          isSuccess: false,
          error: errorData['error']?.toString() ?? e.message ?? 'Kayıt hatası',
        );
      }
      return Result(isSuccess: false, error: e.message ?? 'Ağ hatası');
    } catch (e) {
      print('❌ Unexpected error during register: $e');
      return Result(isSuccess: false, error: e.toString());
    }
  }
}
