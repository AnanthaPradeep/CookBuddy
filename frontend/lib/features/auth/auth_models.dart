class AuthUser {
  AuthUser({
    required this.id,
    required this.email,
    required this.name,
    required this.country,
  });

  final String id;
  final String email;
  final String name;
  final String country;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json["id"],
      email: json["email"],
      name: json["name"] ?? "",
      country: json["country"] ?? "",
    );
  }
}

class AuthResponse {
  AuthResponse({
    required this.token,
    required this.refreshToken,
    required this.user,
  });

  final String token;
  final String refreshToken;
  final AuthUser user;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json["token"],
      refreshToken: json["refreshToken"],
      user: AuthUser.fromJson(json["user"]),
    );
  }
}
