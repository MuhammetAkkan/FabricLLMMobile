import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/network/result.dart';
import 'documentation_controller.dart';
import '../data/models/documentation_models.dart';

class DocumentationScreen extends ConsumerStatefulWidget {
  const DocumentationScreen({super.key});

  @override
  ConsumerState<DocumentationScreen> createState() =>
      _DocumentationScreenState();
}

class _DocumentationScreenState extends ConsumerState<DocumentationScreen> {
  int _currentPage = 1;
  static const int _pageSize = 10;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref
          .read(documentationControllerProvider.notifier)
          .loadDocumentations(pageNumber: _currentPage, pageSize: _pageSize),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(documentationControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dokümantasyon'),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showCreateDialog(context),
          ),
        ],
      ),
      body: state is DocumentationLoading
          ? const Center(child: CircularProgressIndicator())
          : state is DocumentationError
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Hata: ${state.message}',
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => ref
                        .read(documentationControllerProvider.notifier)
                        .loadDocumentations(
                          pageNumber: _currentPage,
                          pageSize: _pageSize,
                        ),
                    child: const Text('Tekrar Dene'),
                  ),
                ],
              ),
            )
          : state is DocumentationLoaded
          ? _buildDocumentationList(state.pagedResult)
          : const Center(child: Text('Dokümantasyon bulunamadı')),
    );
  }

  Widget _buildDocumentationList(PagedResult<DocumentationDto> pagedResult) {
    final items = pagedResult.items;

    return Column(
      children: [
        Expanded(
          child: items.isEmpty
              ? const Center(child: Text('Henüz dokümantasyon yok'))
              : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final doc = items[index];
                    return _buildDocumentationCard(doc);
                  },
                ),
        ),
        _buildPagination(pagedResult),
      ],
    );
  }

  Widget _buildDocumentationCard(DocumentationDto doc) {
    final dateFormat = DateFormat('dd.MM.yyyy HH:mm');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ExpansionTile(
        title: Text(
          doc.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Oluşturan: ${doc.createdByUserName} - ${dateFormat.format(doc.createdAt)}',
          style: const TextStyle(fontSize: 12),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(doc.content),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.edit, size: 18),
                      label: const Text('Düzenle'),
                      onPressed: () => _showEditDialog(context, doc),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      icon: const Icon(Icons.delete, size: 18),
                      label: const Text('Sil'),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      onPressed: () => _confirmDelete(context, doc),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPagination(PagedResult<DocumentationDto> pagedResult) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ElevatedButton(
            onPressed: pagedResult.hasPreviousPage
                ? () {
                    setState(() => _currentPage--);
                    ref
                        .read(documentationControllerProvider.notifier)
                        .loadDocumentations(
                          pageNumber: _currentPage,
                          pageSize: _pageSize,
                        );
                  }
                : null,
            child: const Text('Önceki'),
          ),
          Text('Sayfa $_currentPage / ${pagedResult.totalPages}'),
          ElevatedButton(
            onPressed: pagedResult.hasNextPage
                ? () {
                    setState(() => _currentPage++);
                    ref
                        .read(documentationControllerProvider.notifier)
                        .loadDocumentations(
                          pageNumber: _currentPage,
                          pageSize: _pageSize,
                        );
                  }
                : null,
            child: const Text('Sonraki'),
          ),
        ],
      ),
    );
  }

  void _showCreateDialog(BuildContext context) {
    final titleController = TextEditingController();
    final contentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yeni Dokümantasyon'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Başlık'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: contentController,
                decoration: const InputDecoration(labelText: 'İçerik'),
                maxLines: 5,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (titleController.text.isNotEmpty &&
                  contentController.text.isNotEmpty) {
                final success = await ref
                    .read(documentationControllerProvider.notifier)
                    .createDocumentation(
                      title: titleController.text,
                      content: contentController.text,
                    );
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        success
                            ? 'Dokümantasyon oluşturuldu'
                            : 'Oluşturulamadı',
                      ),
                    ),
                  );
                }
              }
            },
            child: const Text('Oluştur'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, DocumentationDto doc) {
    final titleController = TextEditingController(text: doc.title);
    final contentController = TextEditingController(text: doc.content);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dokümantasyonu Düzenle'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Başlık'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: contentController,
                decoration: const InputDecoration(labelText: 'İçerik'),
                maxLines: 5,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await ref
                  .read(documentationControllerProvider.notifier)
                  .updateDocumentation(
                    id: doc.id,
                    title: titleController.text,
                    content: contentController.text,
                  );
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Güncellendi' : 'Güncellenemedi'),
                  ),
                );
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, DocumentationDto doc) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Silme Onayı'),
        content: Text(
          '"${doc.title}" dokümantasyonunu silmek istediğinizden emin misiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final success = await ref
                  .read(documentationControllerProvider.notifier)
                  .deleteDocumentation(doc.id);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(success ? 'Silindi' : 'Silinemedi')),
                );
              }
            },
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }
}
