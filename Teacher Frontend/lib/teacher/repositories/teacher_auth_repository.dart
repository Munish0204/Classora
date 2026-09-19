import 'dart:convert';

import 'package:http/http.dart' as http;

class TeacherAuthRepository {
  // Physical Android devices reach the development machine through its LAN IP.
  static const baseUrl = 'http://10.13.178.249:8001/api';

  Future<Map<String, dynamic>> login({required String email, required String password}) {
    return _post('/auth/login', {'email': email.trim(), 'password': password, 'role': 'teacher'});
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String employeeId,
    required String password,
  }) {
    return _post('/auth/register', {
      'name': name.trim(),
      'email': email.trim(),
      'employeeId': employeeId.trim(),
      'password': password,
      'role': 'teacher',
    });
  }

  Future<Map<String, dynamic>> forgotPassword(String email) {
    return _post('/auth/forgot-password', {'email': email.trim(), 'role': 'teacher'});
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    final decoded = jsonDecode(response.body);
    final data = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data['message']?.toString() ?? 'Request failed');
    }
    return data;
  }
}
