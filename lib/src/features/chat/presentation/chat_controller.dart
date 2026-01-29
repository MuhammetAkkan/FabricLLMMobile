import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/chat_repository.dart';
import '../data/models/chat_models.dart';

// States
class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;

  ChatState({this.messages = const [], this.isLoading = false, this.error});

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? error,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error, // If not passed, we clear error
    );
  }
}

final chatControllerProvider = StateNotifierProvider<ChatController, ChatState>(
  (ref) {
    return ChatController(ref.read(chatRepositoryProvider));
  },
);

class ChatController extends StateNotifier<ChatState> {
  final ChatRepository _repo;

  ChatController(this._repo) : super(ChatState()) {
    // Optionally load history on init
    // loadHistory();
  }

  /// Geçmiş sohbetten mesaj yükle
  void loadHistoryMessage(ChatHistoryDto historyItem) {
    final userMsg = ChatMessage(
      id: historyItem.id.toString(),
      text: historyItem.userMessage,
      isUser: true,
      timestamp: historyItem.createdAt,
    );

    final aiMsg = ChatMessage(
      id: '${historyItem.id}_ai',
      text: historyItem.aiResponse,
      isUser: false,
      timestamp: historyItem.createdAt,
    );

    // Mesajları conversation'a ekle (en üste)
    state = state.copyWith(messages: [aiMsg, userMsg, ...state.messages]);
  }

  /// Tüm konuşmayı temizle
  void clearConversation() {
    state = ChatState();
  }

  Future<void> sendMessage(String text) async {
    if (text.isEmpty) return;

    final userMsg = ChatMessage(
      id: DateTime.now().toString(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );

    // Optimistic update
    state = state.copyWith(
      messages: [userMsg, ...state.messages],
      isLoading: true,
      error: null,
    );

    final result = await _repo.chatWithAi(text);

    if (result.isSuccess && result.value != null) {
      final aiMsg = ChatMessage(
        id: DateTime.now().add(const Duration(milliseconds: 1)).toString(),
        text: result.value!,
        isUser: false,
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        messages: [aiMsg, ...state.messages],
        isLoading: false,
      );
    } else {
      state = state.copyWith(
        isLoading: false,
        error: result.error ?? 'Failed to get response',
      );
    }
  }
}

final chatHistoryProvider = FutureProvider.autoDispose<List<ChatHistoryDto>>((
  ref,
) async {
  final repo = ref.read(chatRepositoryProvider);
  // Fetch first page for now
  final result = await repo.getChatHistory(pageNumber: 1, pageSize: 50);
  if (result.isSuccess && result.value != null) {
    return result.value!.items;
  }
  throw Exception(result.error ?? 'Failed to load history');
});
