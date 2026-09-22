import '../services/api_service.dart';

class ApiClient {
  Future<Map<String, dynamic>> get(String endpoint) => ApiService.get(endpoint);

  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) => ApiService.post(endpoint, body);

  Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) => ApiService.put(endpoint, body);

  Future<Map<String, dynamic>> delete(String endpoint) => ApiService.delete(endpoint);
}