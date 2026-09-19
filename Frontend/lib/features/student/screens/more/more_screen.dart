import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_localizations.dart';
import '../../../../app/language_provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../auth/screens/login_screen.dart';
import '../academic_calendar/academic_calendar_screen.dart';
import '../fees/fee_details_screen.dart';
import '../help_support/help_support_screen.dart';
import '../messages/messages_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  String? profileImage;

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    try {
      final response = await ApiService.get(AppConstants.meEndpoint);
      final user = response['user'];
      if (mounted && user is Map<String, dynamic>) {
        setState(() {
          final value = user['profileImage']?.toString().trim();
          profileImage = value == null || value.isEmpty ? null : value;
        });
      }
    } catch (_) {}
  }

  ImageProvider<Object>? _profileImageProvider() {
    final image = profileImage;
    if (image == null || image.isEmpty) return null;
    if (image.startsWith('data:image/')) {
      return MemoryImage(base64Decode(image.split(',').last));
    }
    return NetworkImage(image);
  }

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
    String t(String key) => AppLocalizations.text(key, language.languageCode);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Theme.of(context).colorScheme.onSurface,
            size: 20,
          ),
        ),
        title: Text(
          t('more'),
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 25),
        children: [
          _profileHeader(),
          const SizedBox(height: 10),
          _menuCard(),
          const SizedBox(height: 10),
          _logoutButton(),
        ],
      ),
    );
  }

  Widget _profileHeader() {
    return GestureDetector(
      onTap: _openProfile,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0xFFE7EAF0)),
        ),
        child: Row(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFEAF2FF),
                border: Border.all(color: const Color(0xFFD9E4F7)),
              ),
              child: CircleAvatar(
                radius: 30,
                backgroundColor: const Color(0xFFEAF2FF),
                backgroundImage: _profileImageProvider(),
                child: _profileImageProvider() == null
                    ? const Icon(
                        Icons.person,
                        size: 34,
                        color: Color(0xFF6C7A90),
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.text(
                      'student_profile',
                      context.read<LanguageProvider>().languageCode,
                    ),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'View your profile details',
                    style: TextStyle(color: Color(0xFF667085), fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF7A8494)),
          ],
        ),
      ),
    );
  }

  Widget _menuCard() {
    final language = context.watch<LanguageProvider>();
    String t(String key) => AppLocalizations.text(key, language.languageCode);

    final items = [
      (Icons.person_outline_rounded, t('my_profile'), _openProfile),
      (
        Icons.calendar_month_outlined,
        t('academic_calendar'),
        () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AcademicCalendarScreen()),
          );
        },
      ),
      (
        Icons.account_balance_wallet_outlined,
        t('fee_details'),
        () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FeeDetailsScreen()),
          );
        },
      ),
      (
        Icons.mail_outline_rounded,
        t('messages'),
        () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MessagesScreen()),
          );
        },
      ),
      (
        Icons.settings_outlined,
        t('settings'),
        () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          );
        },
      ),
      (
        Icons.help_outline_rounded,
        t('help_support'),
        () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HelpSupportScreen()),
          );
        },
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE7EAF0)),
      ),
      child: Column(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            _menuItem(items[index].$1, items[index].$2, items[index].$3),
            if (index < items.length - 1) _divider(),
          ],
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 56,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(icon, size: 21, color: const Color(0xFF667085)),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF3E4652),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF7A8494)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider() {
    return const Padding(
      padding: EdgeInsets.only(left: 50),
      child: Divider(height: 1, color: Color(0xFFF0F1F4)),
    );
  }

  Widget _logoutButton() {
    return InkWell(
      onTap: _showLogoutDialog,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0xFFE7EAF0)),
        ),
        child: const Row(
          children: [
            Icon(Icons.logout_rounded, color: Color(0xFFD95353), size: 21),
            SizedBox(width: 15),
            Text(
              'Logout',
              style: TextStyle(
                color: Color(0xFFD95353),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StudentProfileScreen()),
    );
  }

  void _showLogoutDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _logout();
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: Color(0xFFD95353)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    await StorageService.clear();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }
}
