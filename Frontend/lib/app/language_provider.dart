import 'package:flutter/material.dart';

import '../core/services/storage_service.dart';

class LanguageProvider extends ChangeNotifier {
  String _languageCode = 'en';

  String get languageCode => _languageCode;

  String get languageName => languageNames[_languageCode] ?? 'English';

  static const languageNames = {
    'en': 'English',
    'ta': 'தமிழ்',
    'hi': 'हिन्दी',
    'ml': 'മലയാളം',
    'te': 'తెలుగు',
    'kn': 'ಕನ್ನಡ',
    'bn': 'বাংলা',
    'mr': 'मराठी',
    'gu': 'ગુજરાતી',
    'pa': 'ਪੰਜਾਬੀ',
  };

  Future<void> load() async {
    _languageCode = await StorageService.getLanguage() ?? 'en';
    notifyListeners();
  }

  Future<void> changeLanguage(String code) async {
    if (!languageNames.containsKey(code)) return;
    _languageCode = code;
    await StorageService.saveLanguage(code);
    notifyListeners();
  }
}
