import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/language_provider.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  static const languages = [
    ('en', 'English', 'English'),
    ('ta', 'Tamil', 'தமிழ்'),
    ('hi', 'Hindi', 'हिन्दी'),
    ('ml', 'Malayalam', 'മലയാളം'),
    ('te', 'Telugu', 'తెలుగు'),
    ('kn', 'Kannada', 'ಕನ್ನಡ'),
    ('bn', 'Bengali', 'বাংলা'),
    ('mr', 'Marathi', 'मराठी'),
    ('gu', 'Gujarati', 'ગુજરાતી'),
    ('pa', 'Punjabi', 'ਪੰਜਾਬੀ'),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LanguageProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Language'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: languages.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final language = languages[index];
          final selected = provider.languageCode == language.$1;
          return Card(
            shape: RoundedRectangleBorder(
              side: BorderSide(
                color: selected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).dividerColor,
                width: selected ? 1.5 : 1,
              ),
              borderRadius: BorderRadius.circular(13),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Text(language.$1.toUpperCase(), style: const TextStyle(fontSize: 10)),
              ),
              title: Text(language.$3),
              subtitle: Text(language.$2),
              trailing: selected
                  ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary)
                  : null,
              onTap: () async {
                await provider.changeLanguage(language.$1);
                if (context.mounted) Navigator.pop(context);
              },
            ),
          );
        },
      ),
    );
  }
}
