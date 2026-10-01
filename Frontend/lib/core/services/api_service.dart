import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/app_constants.dart';
import 'storage_service.dart';

class ApiService {
  static String get baseUrl => AppConstants.baseUrl;

  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final token = await StorageService.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> get(
    String endpoint,
  ) async {
    final token = await StorageService.getToken();

    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );

    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final token = await StorageService.getToken();

    final response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> delete(
    String endpoint,
  ) async {
    final token = await StorageService.getToken();

    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );

    return _handleResponse(response);
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    String? role,
  }) {
    final body = <String, dynamic>{
      'email': email,
      'password': password,
    };

    if (role != null && role.isNotEmpty) {
      body['role'] = role;
    }

    return post('/auth/login', body);
  }

  static Future<Map<String, dynamic>> teacherLogin({
    required String email,
    required String password,
  }) {
    return post('/teacher/login', {
      'email': email,
      'password': password,
    });
  }

  static Future<Map<String, dynamic>> forgotPassword({
    required String email,
  }) {
    return post('/auth/forgot-password', {
      'email': email,
    });
  }

  static Map<String, dynamic> _handleResponse(
    http.Response response,
  ) {
    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'Invalid response from server (${response.statusCode})',
      );
    }

    final data = decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{};

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    throw Exception(
      data['message']?.toString() ??
          'Request failed (${response.statusCode})',
    );
  }
}