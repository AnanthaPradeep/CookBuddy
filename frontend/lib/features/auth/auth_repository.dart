import "../../data/services/api_client.dart";
import "auth_models.dart";

class AuthRepository {
  AuthRepository(this._client);

  final ApiClient _client;

  Future<AuthResponse> signup({
    required String email,
    required String password,
    required String name,
    String? country,
  }) async {
    final response = await _client.post(
      "/auth/signup",
      data: {
        "email": email,
        "password": password,
        "name": name,
        ...?((country == null) ? null : {"country": country}),
      },
    );
    return AuthResponse.fromJson(response.data);
  }

  Future<void> sendOtp({required String email}) async {
    await _client.post("/auth/send-otp", data: {"email": email});
  }

  Future<AuthResponse> verifyOtp({
    required String email,
    required String code,
  }) async {
    final response = await _client.post(
      "/auth/verify-otp",
      data: {"email": email, "code": code},
    );
    return AuthResponse.fromJson(response.data);
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      "/auth/login",
      data: {"email": email, "password": password},
    );
    return AuthResponse.fromJson(response.data);
  }

  Future<String?> forgotPassword({required String email}) async {
    final response = await _client.post(
      "/auth/forgot-password",
      data: {"email": email},
    );
    return response.data["resetToken"] as String?;
  }

  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    await _client.post(
      "/auth/reset-password",
      data: {"token": token, "password": password},
    );
  }

  Future<AuthResponse> refreshToken(String email, String refreshToken) async {
    final response = await _client.post(
      "/auth/refresh",
      data: {"email": email, "refreshToken": refreshToken},
    );
    return AuthResponse.fromJson(response.data);
  }
}
