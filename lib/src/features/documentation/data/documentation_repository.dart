import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/result.dart';
import 'models/documentation_models.dart';

final documentationRepositoryProvider = Provider<DocumentationRepository>((
  ref,
) {
  return DocumentationRepository(ref.read(apiClientProvider).dio);
});

class DocumentationRepository {
  final Dio _dio;

  DocumentationRepository(this._dio);

  /// GET /api/Documentation/get-all-with-pagination
  /// Tüm dokümantasyonları sayfalı olarak getirir
  Future<Result<PagedResult<DocumentationDto>>> getAllDocumentation({
    int pageNumber = 1,
    int pageSize = 10,
  }) async {
    try {
      print('📚 Fetching documentation - Page: $pageNumber, Size: $pageSize');
      final response = await _dio.get(
        'api/Documentation/get-all-with-pagination',
        queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
      );

      print('✅ Documentation Response Status: ${response.statusCode}');
      print('📦 Documentation Response Data: ${response.data}');

      final resultData = response.data;

      // Null ve type check
      if (resultData == null || resultData is! Map) {
        return Result(isSuccess: false, error: 'Geçersiz yanıt formatı');
      }

      // Backend format check: {data: {...}, error: null} OR {isSuccess: true, value: {...}}
      if (resultData['data'] != null && resultData['error'] == null) {
        final pagedResult = PagedResult.fromJson(
          resultData['data'],
          (item) => DocumentationDto.fromJson(item),
        );
        print('📊 Documentation loaded: ${pagedResult.items.length} items');
        return Result(isSuccess: true, value: pagedResult);
      } else if (resultData['isSuccess'] == true &&
          resultData['value'] != null) {
        final pagedResult = PagedResult.fromJson(
          resultData['value'],
          (item) => DocumentationDto.fromJson(item),
        );
        print('📊 Documentation loaded: ${pagedResult.items.length} items');
        return Result(isSuccess: true, value: pagedResult);
      } else {
        print('❌ Documentation Error: ${resultData['error']}');
        return Result(
          isSuccess: false,
          error: resultData['error']?.toString() ?? 'Yükleme başarısız',
        );
      }
    } on DioException catch (e) {
      print('❌ DioException in getAllDocumentation:');
      print('   Type: ${e.type}');
      print('   Message: ${e.message}');
      print('   Status Code: ${e.response?.statusCode}');
      print('   Response Data: ${e.response?.data}');

      if (e.response != null && e.response!.data is Map) {
        final errorData = e.response!.data as Map;
        return Result(
          isSuccess: false,
          error: errorData['error']?.toString() ?? e.message,
        );
      }
      return Result(isSuccess: false, error: e.message ?? 'Ağ hatası');
    } catch (e) {
      print('❌ Unexpected error in getAllDocumentation: $e');
      return Result(isSuccess: false, error: e.toString());
    }
  }

  /// POST /api/Documentation/create
  /// Yeni dokümantasyon oluşturur
  Future<Result<SuccessCreatedResponse>> createDocumentation({
    required String title,
    required String content,
  }) async {
    try {
      print('📝 Creating documentation: $title');
      final request = CreateDocumentationRequest(
        title: title,
        content: content,
      );

      final response = await _dio.post(
        'api/Documentation/create',
        data: request.toJson(),
      );

      print('✅ Create Response: ${response.statusCode}');
      final resultData = response.data;

      if (resultData == null || resultData is! Map) {
        return Result(isSuccess: false, error: 'Geçersiz yanıt formatı');
      }

      // Backend format check
      if (resultData['data'] != null && resultData['error'] == null) {
        return Result(
          isSuccess: true,
          value: SuccessCreatedResponse.fromJson(resultData['data']),
        );
      } else if (resultData['isSuccess'] == true &&
          resultData['value'] != null) {
        return Result(
          isSuccess: true,
          value: SuccessCreatedResponse.fromJson(resultData['value']),
          message: resultData['message']?.toString(),
        );
      }
      return Result(
        isSuccess: false,
        error: resultData['error']?.toString() ?? 'Oluşturulamadı',
      );
    } on DioException catch (e) {
      print('❌ Create Error: ${e.message}');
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

  /// PUT /api/Documentation/update
  /// Var olan dokümantasyonu günceller
  Future<Result<void>> updateDocumentation({
    required int id,
    String? title,
    String? content,
  }) async {
    try {
      print('✏️ Updating documentation ID: $id');
      final request = UpdateDocumentationRequest(
        id: id,
        title: title,
        content: content,
      );

      final response = await _dio.put(
        'api/Documentation/update',
        data: request.toJson(),
      );

      print('✅ Update Response: ${response.statusCode}');
      final resultData = response.data;

      if (resultData == null || resultData is! Map) {
        return Result(isSuccess: false, error: 'Geçersiz yanıt formatı');
      }

      // Backend format check
      if (resultData['data'] != null && resultData['error'] == null) {
        return Result(isSuccess: true);
      } else if (resultData['isSuccess'] == true) {
        return Result(
          isSuccess: true,
          message: resultData['message']?.toString(),
        );
      }
      return Result(
        isSuccess: false,
        error: resultData['error']?.toString() ?? 'Güncellenemedi',
      );
    } on DioException catch (e) {
      print('❌ Update Error: ${e.message}');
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

  /// DELETE /api/Documentation/delete/{id}
  /// Dokümantasyonu siler
  Future<Result<void>> deleteDocumentation(int id) async {
    try {
      print('🗑️ Deleting documentation ID: $id');
      final response = await _dio.delete('api/Documentation/delete/$id');

      print('✅ Delete Response: ${response.statusCode}');
      final resultData = response.data;

      if (resultData == null || resultData is! Map) {
        return Result(isSuccess: false, error: 'Geçersiz yanıt formatı');
      }

      // Backend format check
      if (resultData['data'] != null && resultData['error'] == null) {
        return Result(isSuccess: true);
      } else if (resultData['isSuccess'] == true) {
        return Result(
          isSuccess: true,
          message: resultData['message']?.toString(),
        );
      }
      return Result(
        isSuccess: false,
        error: resultData['error']?.toString() ?? 'Silinemedi',
      );
    } on DioException catch (e) {
      print('❌ Delete Error: ${e.message}');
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
