import 'package:flutter/foundation.dart';

class AttendanceProvider extends ChangeNotifier {
  bool isLoading = false;
  List<Map<String, dynamic>> records = [];
}