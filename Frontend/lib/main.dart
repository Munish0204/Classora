import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'app/theme.dart';
import 'app/language_provider.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/teacher/providers/mark_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const ClassoraApp());
}

class ClassoraApp extends StatelessWidget {
  const ClassoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()..load()),
        ChangeNotifierProvider(create: (_) => MarkProvider()),
      ],
      child: Consumer<LanguageProvider>(
        builder: (context, language, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Classora',
          locale: Locale(language.languageCode),
          supportedLocales: LanguageProvider.languageNames.keys
              .map((code) => Locale(code))
              .toList(),
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.lightTheme,
          home: const LoginScreen(),
        ),
      ),
    );
  }
}