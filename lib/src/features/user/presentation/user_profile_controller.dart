import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/user_repository.dart';

// State definitions
abstract class UserProfileState {
  const UserProfileState();
}

class UserProfileInitial extends UserProfileState {
  const UserProfileInitial();
}

class UserProfileLoading extends UserProfileState {
  const UserProfileLoading();
}

class UserProfileLoaded extends UserProfileState {
  final String? aiProfile;
  const UserProfileLoaded(this.aiProfile);
}

class UserProfileError extends UserProfileState {
  final String message;
  const UserProfileError(this.message);
}

final userProfileControllerProvider =
    StateNotifierProvider<UserProfileController, UserProfileState>((ref) {
      return UserProfileController(ref.read(userRepositoryProvider));
    });

class UserProfileController extends StateNotifier<UserProfileState> {
  final UserRepository _repo;

  UserProfileController(this._repo) : super(const UserProfileInitial());

  /// Kullanıcının AI profil ayarlarını yükle
  Future<void> loadAiProfile() async {
    state = const UserProfileLoading();
    final result = await _repo.getAiProfile();

    if (result.isSuccess) {
      state = UserProfileLoaded(result.value);
    } else {
      state = UserProfileError(result.error ?? 'Profil yüklenemedi');
    }
  }

  /// AI profil ayarlarını güncelle
  Future<bool> updateAiProfile(String newSystemInstruction) async {
    state = const UserProfileLoading();
    final result = await _repo.updateAiProfile(newSystemInstruction);

    if (result.isSuccess) {
      // Güncelleme başarılı, profili tekrar yükle
      await loadAiProfile();
      return true;
    } else {
      state = UserProfileError(result.error ?? 'Profil güncellenemedi');
      return false;
    }
  }
}
