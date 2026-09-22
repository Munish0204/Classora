import 'package:flutter/foundation.dart';

import '../repositories/student_repository.dart';

class StudentProvider extends ChangeNotifier {
  StudentProvider({StudentRepository? repository}) : _repository = repository ?? StudentRepository();

  final StudentRepository _repository;
  bool isLoading = false;
  Object? error;
  Map<String, dynamic>? dashboard;

  Future<void> loadDashboard() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      dashboard = await _repository.getDashboard();
    } catch (value) {
      error = value;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}