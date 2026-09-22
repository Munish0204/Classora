class RegisterModel {
  const RegisterModel({required this.name, required this.email, required this.password, this.role = 'student'});

  final String name;
  final String email;
  final String password;
  final String role;

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'password': password,
        'role': role,
      };
}