import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_localizations.dart';
import '../../../../app/language_provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/storage_service.dart';
import '../../../auth/screens/login_screen.dart';
import 'edit_profile_screen.dart';

class StudentProfileScreen extends StatefulWidget {
  const StudentProfileScreen({super.key});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  Map<String, dynamic> user = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final response = await ApiService.get(AppConstants.meEndpoint);
      final profile = response['user'];
      if (mounted && profile is Map<String, dynamic>) {
        setState(() {
          user = profile;
          isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
  String _value(String key, [String fallback = 'Not provided']) {
    final value = user[key]?.toString().trim();
    return value == null || value.isEmpty ? fallback : value;
  }

  Future<void> _logout() async {
    await StorageService.clear();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
    String t(String key) => AppLocalizations.text(key, language.languageCode);
    final name = _value('name', 'Student');
    final role = _value('role', 'Student');
    final profileImage = _value('profileImage', '');

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Theme.of(context).colorScheme.onSurface,
            size: 20,
          ),
        ),
        title: Text(
          t('my_profile'),
          style: TextStyle(
            color: Color(0xFF20293A),
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                child: Column(
                  children: [
                    _profileHeader(
                      name: name,
                      role: role,
                      profileImage: profileImage,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _openEditProfile,
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit Profile'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _sectionTitle('Personal Information'),
                    const SizedBox(height: 10),
                    _profileItem(
                      Icons.person_outline_rounded,
                      'Full Name',
                      name,
                    ),
                    _profileItem(
                      Icons.email_outlined,
                      'Email',
                      _value('email'),
                    ),
                    _profileItem(
                      Icons.phone_outlined,
                      'Phone',
                      _value('phone'),
                    ),
                    const SizedBox(height: 20),
                    _sectionTitle('Academic Information'),
                    const SizedBox(height: 10),
                    _profileItem(
                      Icons.school_outlined,
                      'School',
                      _value('schoolName'),
                    ),
                    _profileItem(
                      Icons.class_outlined,
                      'Class',
                      _value('className'),
                    ),
                    _profileItem(
                      Icons.badge_outlined,
                      'Roll Number',
                      _value('rollNumber'),
                    ),
                    _profileItem(
                      Icons.calendar_month_outlined,
                      'Academic Year',
                      _value('academicYear'),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: OutlinedButton.icon(
                        onPressed: _showLogoutDialog,
                        icon: const Icon(
                          Icons.logout_rounded,
                          color: Color(0xFFE24A4A),
                        ),
                        label: Text(
                          t('logout'),
                          style: TextStyle(
                            color: Color(0xFFE24A4A),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFF0B5B5)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _profileHeader({
    required String name,
    required String role,
    required String profileImage,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE4E9F1)),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: const Color(0xFFE5EDFF),
            backgroundImage:
                profileImage.isEmpty ? null : _imageProvider(profileImage),
            child: profileImage.isEmpty
                ? const Icon(
                    Icons.person_rounded,
                    size: 55,
                    color: Color(0xFF485AC5),
                  )
                : null,
          ),
          const SizedBox(height: 15),
          Text(
            name,
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            role,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF737E90),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF20293A),
        ),
      ),
    );
  }

  Future<void> _openEditProfile() async {
    final updatedUser = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(profile: user),
      ),
    );

    if (mounted && updatedUser != null) {
      setState(() => user = updatedUser);
    }
  }

  ImageProvider<Object> _imageProvider(String image) {
    if (image.startsWith('data:image/')) {
      return MemoryImage(base64Decode(image.split(',').last));
    }
    return NetworkImage(image);
  }

  Widget _profileItem(IconData icon, String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE4E9F1)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF0FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF485AC5), size: 21),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF8A93A2),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
              style: TextStyle(color: Color(0xFFE24A4A)),
            ),
          ),
        ],
      ),
    );
  }
}
