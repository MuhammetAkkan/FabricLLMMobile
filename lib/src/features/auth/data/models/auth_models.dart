// Authentication Models

class LoginRequest {
  final String emailOrUserName;
  final String password;

  LoginRequest({required this.emailOrUserName, required this.password});

  Map<String, dynamic> toJson() {
    return {'emailOrUserName': emailOrUserName, 'password': password};
  }
}

class LoginResponse {
  final String token;
  final String refreshToken;
  final DateTime expiration;
  final String? userName; // Kullanıcı adı (opsiyonel, backend dönmeyebilir)

  LoginResponse({
    required this.token,
    required this.refreshToken,
    required this.expiration,
    this.userName,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token'],
      refreshToken: json['refreshToken'],
      expiration: DateTime.parse(json['expiration']),
      userName: json['userName'], // Backend'den gelirse al
    );
  }
}

class RegisterRequest {
  final String userName;
  final String email;
  final String password;

  RegisterRequest({
    required this.userName,
    required this.email,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {'userName': userName, 'email': email, 'password': password};
  }
}

class RegisterResponse {
  final int id;
  final String message;

  RegisterResponse({required this.id, required this.message});

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(id: json['id'], message: json['message']);
  }
}
