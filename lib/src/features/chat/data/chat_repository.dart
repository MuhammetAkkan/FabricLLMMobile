import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/result.dart';
import 'models/chat_models.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.read(apiClientProvider).dio);
});

class ChatRepository {
  final Dio _dio;

  ChatRepository(this._dio);

  /// POST /api/Chat/ChatWithAi
  /// Kullanıcı mesajını AI'ya gönderir ve yanıt alır
  Future<Result<String>> chatWithAi(String userMessage) async {
    try {
      print('🤖 Sending message to AI: "$userMessage"');
      final request = ChatWithAiRequest(userMessage: userMessage);
      final response = await _dio.post(
        'api/Chat/ChatWithAi',
        data: request.toJson(),
      );

      print('✅ AI Response Status: ${response.statusCode}');
      print('📦 AI Response Data: ${response.data}');

      final resultData = response.data;

      // Null ve type check
      if (resultData == null || resultData is! Map) {
        return Result(isSuccess: false, error: 'Geçersiz yanıt formatı');
      }

      // Backend format: {data: {...}, error: null}
      if (resultData['data'] != null && resultData['error'] == null) {
        final aiResponse = resultData['data']['aiResponse'];
        print('💬 AI Reply: $aiResponse');
        return Result(isSuccess: true, value: aiResponse);
      } else if (resultData['isSuccess'] == true &&
          resultData['value'] != null) {
        // Fallback for {isSuccess: true, value: {...}} format
        print('💬 AI Reply: ${resultData['value']['aiResponse']}');
        return Result(
          isSuccess: true,
          value: resultData['value']['aiResponse'],
        );
      }
      print('❌ AI Error: ${resultData['error']}');
      return Result(
        isSuccess: false,
        error: resultData['error']?.toString() ?? 'Yanıt alınamadı',
      );
    } on DioException catch (e) {
      print('❌ DioException in chatWithAi:');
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
      print('❌ Unexpected error in chatWithAi: $e');
      return Result(isSuccess: false, error: e.toString());
    }
  }

  /// GET /api/ChatHistory/GetAllChatHistoryWithPagination
  /// Kullanıcının sohbet geçmişini sayfalı olarak getirir
  Future<Result<PagedResult<ChatHistoryDto>>> getChatHistory({
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    try {
      print('📜 Fetching chat history - Page: $pageNumber, Size: $pageSize');
      final response = await _dio.get(
        'api/ChatHistory/GetAllChatHistoryWithPagination',
        queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
      );

      print('✅ History Response Status: ${response.statusCode}');
      print('📦 History Response Data: ${response.data}');

      final resultData = response.data;

      // Null ve type check
      if (resultData == null || resultData is! Map) {
        return Result(isSuccess: false, error: 'Geçersiz yanıt formatı');
      }

      // Backend format check: {data: {...}, error: null} OR {isSuccess: true, value: {...}}
      if (resultData['data'] != null && resultData['error'] == null) {
        // Format: {data: {items: [...], totalCount: ..., ...}, error: null}
        final pagedResult = PagedResult.fromJson(
          resultData['data'],
          (item) => ChatHistoryDto.fromJson(item),
        );
        print('📊 History loaded: ${pagedResult.items.length} items');
        return Result(isSuccess: true, value: pagedResult);
      } else if (resultData['isSuccess'] == true &&
          resultData['value'] != null) {
        // Format: {isSuccess: true, value: {items: [...], ...}}
        final pagedResult = PagedResult.fromJson(
          resultData['value'],
          (item) => ChatHistoryDto.fromJson(item),
        );
        print('📊 History loaded: ${pagedResult.items.length} items');
        return Result(isSuccess: true, value: pagedResult);
      } else {
        print('❌ History Error: ${resultData['error']}');
        return Result(
          isSuccess: false,
          error: resultData['error']?.toString() ?? 'Geçmiş yüklenemedi',
        );
      }
    } on DioException catch (e) {
      print('❌ DioException in getChatHistory:');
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
      print('❌ Unexpected error in getChatHistory: $e');
      return Result(isSuccess: false, error: e.toString());
    }
  }
}
