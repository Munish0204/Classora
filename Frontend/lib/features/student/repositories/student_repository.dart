import '../../../core/network/api_client.dart';

class StudentRepository {
  StudentRepository({ApiClient? client}) : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<Map<String, dynamic>> getDashboard() => _client.get('/students/dashboard');
  Future<Map<String, dynamic>> getProfile() => _client.get('/students/profile');
}