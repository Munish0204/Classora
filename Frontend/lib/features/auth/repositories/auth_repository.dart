import '../../../core/constants/app_constants.dart';
import '../../../core/services/api_service.dart';

class AuthRepository {
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    String? role,
  }) async {
    return await ApiService.post(
      AppConstants.loginEndpoint,
      {
        'email': email,
        'password': password,
        if (role != null && role.isNotEmpty) 'role': role,
      },
    );
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String phone = '',
    String schoolName = '',
    String className = '',
    String rollNumber = '',
    String academicYear = '',
  }) async {
    return await ApiService.post(
      AppConstants.registerEndpoint,
      {
        'name': name,
        'email': email,
        'password': password,
        'role': role,
        'phone': phone,
        'schoolName': schoolName,
        'className': className,
        'rollNumber': rollNumber,
        'academicYear': academicYear,
      },
    );
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    return await ApiService.get(
      AppConstants.meEndpoint,
    );
  }
}
