import "package:flutter_riverpod/flutter_riverpod.dart";
import "../../data/services/providers.dart";
import "auth_models.dart";
import "auth_repository.dart";

class AuthState {
  const AuthState({
    this.user,
    this.token,
    this.refreshToken,
    this.isLoading = false,
    this.error,
  });

  final AuthUser? user;
  final String? token;
  final String? refreshToken;
  final bool isLoading;
  final String? error;

  AuthState copyWith({
    AuthUser? user,
    String? token,
    String? refreshToken,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      user: user ?? this.user,
      token: token ?? this.token,
      refreshToken: refreshToken ?? this.refreshToken,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repo) : super(const AuthState());

  final AuthRepository _repo;

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repo.login(email: email, password: password);
      state = AuthState(
        user: response.user,
        token: response.token,
        refreshToken: response.refreshToken,
      );
    } catch (err) {
      state = state.copyWith(isLoading: false, error: err.toString());
    }
  }

  Future<void> signup(
    String email,
    String password,
    String name,
    String? country,
  ) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repo.signup(
        email: email,
        password: password,
        name: name,
        country: country,
      );
      state = AuthState(
        user: response.user,
        token: response.token,
        refreshToken: response.refreshToken,
      );
    } catch (err) {
      state = state.copyWith(isLoading: false, error: err.toString());
    }
  }

  Future<void> sendOtp(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.sendOtp(email: email);
      state = state.copyWith(isLoading: false);
    } catch (err) {
      state = state.copyWith(isLoading: false, error: err.toString());
    }
  }

  Future<void> verifyOtp(String email, String code) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repo.verifyOtp(email: email, code: code);
      state = AuthState(
        user: response.user,
        token: response.token,
        refreshToken: response.refreshToken,
      );
    } catch (err) {
      state = state.copyWith(isLoading: false, error: err.toString());
    }
  }

  Future<String?> forgotPassword(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final token = await _repo.forgotPassword(email: email);
      state = state.copyWith(isLoading: false);
      return token;
    } catch (err) {
      state = state.copyWith(isLoading: false, error: err.toString());
      return null;
    }
  }

  Future<void> resetPassword(String token, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.resetPassword(token: token, password: password);
      state = state.copyWith(isLoading: false);
    } catch (err) {
      state = state.copyWith(isLoading: false, error: err.toString());
    }
  }

  void logout() {
    state = const AuthState();
  }

  Future<void> refresh() async {
    if (state.user == null || state.refreshToken == null) return;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _repo.refreshToken(
        state.user!.email,
        state.refreshToken!,
      );
      state = AuthState(
        user: response.user,
        token: response.token,
        refreshToken: response.refreshToken,
      );
    } catch (err) {
      state = state.copyWith(isLoading: false, error: err.toString());
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.read(apiClientProvider));
});

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) {
    return AuthController(ref.read(authRepositoryProvider));
  },
);
