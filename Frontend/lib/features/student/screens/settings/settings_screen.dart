import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_localizations.dart';
import '../../../../app/language_provider.dart';
import '../change_password/change_password_screen.dart';
import '../language/language_screen.dart';
import '../legal/privacy_policy_screen.dart';
import '../legal/terms_screen.dart';
import '../notifications/notifications_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
    String text(String key) =>
        AppLocalizations.text(key, language.languageCode);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          text('settings'),
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 25),
        children: [
          _sectionTitle(context, text('preferences')),
          const SizedBox(height: 8),
          _settingsCard(
            context,
            children: [
              _settingsItem(
                context,
                icon: Icons.notifications_none_rounded,
                title: text('notifications'),
                subtitle: text('manage_notifications'),
                onTap: () => _open(context, const NotificationsScreen()),
              ),
              _divider(),
              _settingsItem(
                context,
                icon: Icons.language_outlined,
                title: text('language'),
                subtitle: language.languageName,
                onTap: () => _open(context, const LanguageScreen()),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _sectionTitle(context, text('account')),
          const SizedBox(height: 8),
          _settingsCard(
            context,
            children: [
              _settingsItem(
                context,
                icon: Icons.lock_outline_rounded,
                title: text('change_password'),
                subtitle: text('update_password'),
                onTap: () => _open(context, const ChangePasswordScreen()),
              ),
              _divider(),
              _settingsItem(
                context,
                icon: Icons.security_outlined,
                title: text('privacy_security'),
                subtitle: text('manage_security'),
                onTap: () => _showPrivacySecurity(context),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _sectionTitle(context, text('about_section')),
          const SizedBox(height: 8),
          _settingsCard(
            context,
            children: [
              _settingsItem(
                context,
                icon: Icons.info_outline_rounded,
                title: text('about'),
                subtitle: text('about_version'),
                onTap: () => _showAboutDialog(context),
              ),
              _divider(),
              _settingsItem(
                context,
                icon: Icons.description_outlined,
                title: text('terms'),
                onTap: () => _open(context, const TermsScreen()),
              ),
              _divider(),
              _settingsItem(
                context,
                icon: Icons.privacy_tip_outlined,
                title: text('privacy_policy'),
                onTap: () => _open(context, const PrivacyPolicyScreen()),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  void _showPrivacySecurity(BuildContext context) {
    final language = context.read<LanguageProvider>();
    final text = (String key) =>
        AppLocalizations.text(key, language.languageCode);

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(text('privacy_security')),
        content: const Text(
          'Your account information is protected and available only to authorized users. Keep your password private and sign out on shared devices.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).textTheme.bodySmall?.color,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _settingsCard(
    BuildContext context, {
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _settingsItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 21, color: const Color(0xFF66758A)),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodySmall?.color,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null)
              trailing
            else
              const Icon(
                Icons.chevron_right_rounded,
                size: 24,
                color: Color(0xFF7A8494),
              ),
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return const Padding(
      padding: EdgeInsets.only(left: 67),
      child: Divider(height: 1, color: Color(0xFFE9ECF1)),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Classora',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.school_rounded,
        color: Color(0xFF3574D3),
        size: 35,
      ),
      children: const [
        Text(
          'Classora is a smart classroom management application for students, teachers, parents and administrators.',
        ),
      ],
    );
  }
}
