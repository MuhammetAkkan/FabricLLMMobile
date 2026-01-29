import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../data/auth_repository.dart';

// State definitions
abstract class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final String token;
  final String? userName;
  const AuthAuthenticated(this.token, {this.userName});
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) {
    return AuthController(ref.read(authRepositoryProvider));
  },
);

class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _repo;
  final _storage = const FlutterSecureStorage();

  AuthController(this._repo) : super(const AuthInitial()) {
    checkAuth();
  }

  Future<void> checkAuth() async {
    final token = await _storage.read(key: 'auth_token');
    final userName = await _storage.read(key: 'user_name');
    if (token != null) {
      // Ideally we should validate token here or try to fetch profile
      state = AuthAuthenticated(token, userName: userName);
    } else {
      state = const AuthUnauthenticated();
    }
  }

  Future<void> login(String emailOrUser, String password) async {
    print('🚀 Starting login process...');
    state = const AuthLoading();
    final result = await _repo.login(emailOrUser, password);

    print('📊 Login result - isSuccess: ${result.isSuccess}');
    print('📊 Login result - value: ${result.value}');
    print('📊 Login result - error: ${result.error}');
    print('📊 Login result - message: ${result.message}');

    if (result.isSuccess && result.value != null) {
      final token = result.value!.token;
      final userName = result.value!.userName ?? emailOrUser.split('@').first;
      print('✅ Login successful! Token saved.');
      print('👤 Username: $userName');
      print('🔑 Token expiration: ${result.value!.expiration}');
      await _storage.write(key: 'auth_token', value: token);
      await _storage.write(key: 'user_name', value: userName);
      await _storage.write(
        key: 'refresh_token',
        value: result.value!.refreshToken,
      );
      state = AuthAuthenticated(token, userName: userName);
    } else {
      final errorMessage = result.error ?? result.message ?? 'Login failed';
      print('❌ Login failed: $errorMessage');
      state = AuthError(errorMessage);
    }
  }

  Future<bool> register(String userName, String email, String password) async {
    state = const AuthLoading();
    final result = await _repo.register(userName, email, password);

    if (result.isSuccess) {
      print('✅ Registration successful! ID: ${result.value?.id}');
      // Kullanıcı adını kaydet
      await _storage.write(key: 'user_name', value: userName);
      state =
          const AuthUnauthenticated(); // Registration successful, go to login (or auto login?)
      return true;
    } else {
      state = AuthError(result.error ?? 'Registration failed');
      return false;
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'auth_token');
    await _storage.delete(key: 'user_name');
    await _storage.delete(key: 'refresh_token');
    state = const AuthUnauthenticated();
  }
}
