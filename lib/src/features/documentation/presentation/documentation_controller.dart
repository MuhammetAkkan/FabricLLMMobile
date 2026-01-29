import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/documentation_repository.dart';
import '../data/models/documentation_models.dart';
import '../../../core/network/result.dart';

// State definitions
abstract class DocumentationState {
  const DocumentationState();
}

class DocumentationInitial extends DocumentationState {
  const DocumentationInitial();
}

class DocumentationLoading extends DocumentationState {
  const DocumentationLoading();
}

class DocumentationLoaded extends DocumentationState {
  final PagedResult<DocumentationDto> pagedResult;
  const DocumentationLoaded(this.pagedResult);
}

class DocumentationError extends DocumentationState {
  final String message;
  const DocumentationError(this.message);
}

final documentationControllerProvider =
    StateNotifierProvider<DocumentationController, DocumentationState>((ref) {
      return DocumentationController(ref.read(documentationRepositoryProvider));
    });

class DocumentationController extends StateNotifier<DocumentationState> {
  final DocumentationRepository _repo;

  DocumentationController(this._repo) : super(const DocumentationInitial());

  /// Dokümantasyonları sayfalı olarak yükle
  Future<void> loadDocumentations({
    int pageNumber = 1,
    int pageSize = 10,
  }) async {
    state = const DocumentationLoading();
    final result = await _repo.getAllDocumentation(
      pageNumber: pageNumber,
      pageSize: pageSize,
    );

    if (result.isSuccess && result.value != null) {
      state = DocumentationLoaded(result.value!);
    } else {
      state = DocumentationError(
        result.error ?? 'Dokümantasyonlar yüklenemedi',
      );
    }
  }

  /// Yeni dokümantasyon oluştur
  Future<bool> createDocumentation({
    required String title,
    required String content,
  }) async {
    final result = await _repo.createDocumentation(
      title: title,
      content: content,
    );

    if (result.isSuccess) {
      // Başarılı olursa listeyi yenile
      await loadDocumentations();
      return true;
    } else {
      state = DocumentationError(
        result.error ?? 'Dokümantasyon oluşturulamadı',
      );
      return false;
    }
  }

  /// Dokümantasyonu güncelle
  Future<bool> updateDocumentation({
    required int id,
    String? title,
    String? content,
  }) async {
    final result = await _repo.updateDocumentation(
      id: id,
      title: title,
      content: content,
    );

    if (result.isSuccess) {
      // Başarılı olursa listeyi yenile
      await loadDocumentations();
      return true;
    } else {
      state = DocumentationError(
        result.error ?? 'Dokümantasyon güncellenemedi',
      );
      return false;
    }
  }

  /// Dokümantasyonu sil
  Future<bool> deleteDocumentation(int id) async {
    final result = await _repo.deleteDocumentation(id);

    if (result.isSuccess) {
      // Başarılı olursa listeyi yenile
      await loadDocumentations();
      return true;
    } else {
      state = DocumentationError(result.error ?? 'Dokümantasyon silinemedi');
      return false;
    }
  }
}
