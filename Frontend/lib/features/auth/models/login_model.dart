class LoginModel {
  const LoginModel({required this.email, required this.password, this.role});

  final String email;
  final String password;
  final String? role;

  Map<String, dynamic> toJson() => {
        'email': email,
        'password': password,
        if (role != null) 'role': role,
      };
}