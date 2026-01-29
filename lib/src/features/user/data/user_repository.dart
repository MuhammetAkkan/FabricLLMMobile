import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/result.dart';
import 'models/user_models.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(ref.read(apiClientProvider).dio);
});

class UserRepository {
  final Dio _dio;

  UserRepository(this._dio);

  /// GET /api/User/ai-profile
  /// Kullanıcının AI profil ayarlarını getirir
  Future<Result<String?>> getAiProfile() async {
    try {
      final response = await _dio.get('api/User/ai-profile');

      final resultData = response.data;

      // Hata kontrolü
      if (resultData == null || resultData is! Map) {
        return Result(isSuccess: false, error: 'Geçersiz sunucu yanıtı');
      }

      // Format 1: {isSuccess: true, value: ...}
      if (resultData.containsKey('isSuccess')) {
        if (resultData['isSuccess'] == true) {
          return Result(isSuccess: true, value: resultData['value']);
        }
        return Result(
          isSuccess: false,
          error: resultData['error']?.toString() ?? 'Bilinmeyen hata',
        );
      }

      // Format 2: {data: ...}
      if (resultData.containsKey('data')) {
        return Result(isSuccess: true, value: resultData['data']);
      }

      return Result(isSuccess: false, error: 'Geçersiz yanıt formatı');
    } on DioException catch (e) {
      if (e.response != null && e.response!.data is Map) {
        final errorData = e.response!.data as Map;
        return Result(
          isSuccess: false,
          error: errorData['error']?.toString() ?? e.message,
        );
      }
      return Result(isSuccess: false, error: e.message ?? 'Ağ hatası');
    } catch (e) {
      return Result(isSuccess: false, error: e.toString());
    }
  }

  /// PUT /api/User/ai-profile
  /// Kullanıcının AI profil ayarlarını günceller
  Future<Result<void>> updateAiProfile(String newSystemInstruction) async {
    try {
      final request = UpdateAiProfileRequest(
        newSystemInstruction: newSystemInstruction,
      );

      final response = await _dio.put(
        'api/User/ai-profile',
        data: request.toJson(),
      );

      final resultData = response.data;

      // Hata kontrolü
      if (resultData == null || resultData is! Map) {
        return Result(isSuccess: false, error: 'Geçersiz sunucu yanıtı');
      }

      // Format 1: {isSuccess: true, ...}
      if (resultData.containsKey('isSuccess')) {
        if (resultData['isSuccess'] == true) {
          return Result(
            isSuccess: true,
            message: resultData['message']?.toString(),
          );
        }
        return Result(
          isSuccess: false,
          error: resultData['error']?.toString() ?? 'Güncellenemedi',
        );
      }

      // Format 2: {data: ...}
      if (resultData.containsKey('data')) {
        return Result(isSuccess: true, message: 'Başarıyla güncellendi');
      }

      return Result(isSuccess: false, error: 'Geçersiz yanıt formatı');
    } on DioException catch (e) {
      if (e.response != null && e.response!.data is Map) {
        final errorData = e.response!.data as Map;
        return Result(
          isSuccess: false,
          error: errorData['error']?.toString() ?? e.message,
        );
      }
      return Result(isSuccess: false, error: e.message ?? 'Ağ hatası');
    } catch (e) {
      return Result(isSuccess: false, error: e.toString());
    }
  }
}
