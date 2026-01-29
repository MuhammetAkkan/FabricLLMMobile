import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../data/chat_repository.dart';
import '../data/models/chat_models.dart';
import '../../../core/network/result.dart';
import 'chat_controller.dart';

class ChatHistoryScreen extends ConsumerStatefulWidget {
  const ChatHistoryScreen({super.key});

  @override
  ConsumerState<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
}

class _ChatHistoryScreenState extends ConsumerState<ChatHistoryScreen> {
  int _currentPage = 1;
  static const int _pageSize = 20;
  PagedResult<ChatHistoryDto>? _pagedResult;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final result = await ref
        .read(chatRepositoryProvider)
        .getChatHistory(pageNumber: _currentPage, pageSize: _pageSize);

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result.isSuccess && result.value != null) {
          _pagedResult = result.value;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sohbet Geçmişi'),
        backgroundColor: AppColors.primary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pagedResult == null
          ? const Center(child: Text('Geçmiş yüklenemedi'))
          : _buildHistoryList(),
    );
  }

  Widget _buildHistoryList() {
    final items = _pagedResult!.items;

    return Column(
      children: [
        Expanded(
          child: items.isEmpty
              ? const Center(child: Text('Henüz sohbet geçmişi yok'))
              : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final chat = items[index];
                    return _buildChatCard(chat);
                  },
                ),
        ),
        _buildPagination(),
      ],
    );
  }

  Widget _buildChatCard(ChatHistoryDto chat) {
    final dateFormat = DateFormat('dd.MM.yyyy HH:mm');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: () {
          // Geçmiş sohbeti chat controller'a yükle
          ref.read(chatControllerProvider.notifier).loadHistoryMessage(chat);
          // Chat sayfasına geri dön
          context.pop();
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.person, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      chat.userMessage,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.smart_toy, size: 20, color: Colors.blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      chat.aiResponse,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    dateFormat.format(chat.createdAt),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.grey,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPagination() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ElevatedButton(
            onPressed: _pagedResult!.hasPreviousPage
                ? () {
                    setState(() => _currentPage--);
                    _loadHistory();
                  }
                : null,
            child: const Text('Önceki'),
          ),
          Text('Sayfa $_currentPage / ${_pagedResult!.totalPages}'),
          ElevatedButton(
            onPressed: _pagedResult!.hasNextPage
                ? () {
                    setState(() => _currentPage++);
                    _loadHistory();
                  }
                : null,
            child: const Text('Sonraki'),
          ),
        ],
      ),
    );
  }
}
