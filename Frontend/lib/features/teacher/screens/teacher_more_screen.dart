import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/app_localizations.dart';
import '../../../app/language_provider.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../auth/screens/login_screen.dart';
import 'teacher_more_pages.dart';
import 'teacher_timetable_screen.dart';

class TeacherMoreScreen extends StatefulWidget {
  const TeacherMoreScreen({super.key, this.onLogout});

  final VoidCallback? onLogout;

  @override
  State<TeacherMoreScreen> createState() => _TeacherMoreScreenState();
}

class _TeacherMoreScreenState extends State<TeacherMoreScreen> {
  Map<String, dynamic> user = {};
  Map<String, dynamic> teacher = {};

  String get teacherName => user['name']?.toString() ?? 'Teacher';
  String get designation => teacher['designation']?.toString() ?? '';
  String get employeeId => teacher['employeeId']?.toString() ?? '';
  String get email => user['email']?.toString() ?? '';
  String get phone => teacher['phone']?.toString() ?? '';
  String get subject => teacher['subject']?.toString() ?? '';
  String get department => teacher['department']?.toString() ?? '';
  String get qualification => teacher['qualification']?.toString() ?? '';
  String get schoolName => teacher['schoolName']?.toString() ?? '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final response = await ApiService.get('/teacher/profile');
      if (!mounted || response['success'] != true) return;
      setState(() {
        final userData = response['user'];
        final teacherData = response['teacher'];
        user = userData is Map ? Map<String, dynamic>.from(userData) : {};
        teacher = teacherData is Map ? Map<String, dynamic>.from(teacherData) : {};
      });
    } catch (error) {
      debugPrint('Teacher profile loading error: $error');
    }
  }

  void _openPage(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
    String text(String key) =>
        AppLocalizations.text(key, language.languageCode);
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Color(0xFF202124), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(text('more')),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
          children: [
            _profileHeader(),
            const SizedBox(height: 14),
            Container(
              decoration: _boxDecoration(),
              child: Column(
                children: [
                  _menuItem(Icons.person_outline, text('my_profile'), () {
                    _openPage(TeacherProfileScreen(
                      teacherName: teacherName,
                      designation: designation,
                      employeeId: employeeId,
                      email: email,
                      phone: phone,
                      subject: subject,
                      department: department,
                      qualification: qualification,
                      schoolName: schoolName,
                    ));
                  }),
                  _divider(),
                  _menuItem(Icons.school_outlined, text('my_classes'), () {
                    _openPage(const TeacherInfoPage(
                      title: 'My Classes',
                      message: 'Class assignments are not available yet.',
                    ));
                  }),
                  _divider(),
                  _menuItem(Icons.calendar_month_outlined, text('my_timetable'), () {
                    _openPage(const TeacherTimetableScreen());
                  }),
                  _divider(),
                  _menuItem(Icons.event_note_outlined, text('academic_calendar'), () {
                    _openPage(const TeacherAcademicCalendarScreen());
                  }),
                  _divider(),
                  _menuItem(Icons.mail_outline, text('messages'), () {
                    _openPage(const TeacherMessagesScreen());
                  }),
                  _divider(),
                  _menuItem(Icons.settings_outlined, text('settings'), () {
                    _openPage(const TeacherSettingsScreen());
                  }),
                  _divider(),
                  _menuItem(Icons.help_outline, text('help_support'), () {
                    _openPage(const TeacherHelpSupportScreen());
                  }),
                  _divider(),
                  InkWell(
                    onTap: _confirmLogout,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(10),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 17),
                      child: Row(
                        children: [
                          Icon(Icons.logout, color: Color(0xFFE04B4B), size: 22),
                          SizedBox(width: 16),
                          Text(
                            AppLocalizations.text(
                              'logout',
                              context.read<LanguageProvider>().languageCode,
                            ),
                            style: const TextStyle(
                              color: Color(0xFFD94747),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileHeader() {
    final imageUrl = teacher['profileImage']?.toString();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _boxDecoration(),
      child: Row(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: const Color(0xFFEAF0FF),
            backgroundImage:
                imageUrl != null && imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
            child: imageUrl == null || imageUrl.isEmpty
                ? Text(
                    teacherName.isEmpty ? 'T' : teacherName[0].toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF2864D7),
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(teacherName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                if (designation.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(designation,
                      style: const TextStyle(color: Color(0xFF6F747D), fontSize: 13)),
                ],
                if (employeeId.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text('Employee ID: $employeeId',
                      style: const TextStyle(color: Color(0xFF7B8088), fontSize: 12)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: const Color(0xFF59616C), size: 23),
      title: Text(title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_right, color: Color(0xFF626871)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
    );
  }

  Widget _divider() => const Divider(
        height: 1,
        thickness: 0.7,
        color: Color(0xFFECEDEF),
        indent: 16,
        endIndent: 16,
      );

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.text(
          'logout',
          context.read<LanguageProvider>().languageCode,
        )),
        content: Text(AppLocalizations.text(
          'confirm_logout',
          context.read<LanguageProvider>().languageCode,
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppLocalizations.text(
              'cancel',
              context.read<LanguageProvider>().languageCode,
            )),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE04B4B),
              foregroundColor: Colors.white,
            ),
            child: Text(AppLocalizations.text(
              'logout',
              context.read<LanguageProvider>().languageCode,
            )),
          ),
        ],
      ),
    );
    if (shouldLogout != true) return;
    if (widget.onLogout != null) {
      widget.onLogout!.call();
      return;
    }

    await StorageService.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }
}

class TeacherProfileScreen extends StatelessWidget {
  const TeacherProfileScreen({
    super.key,
    required this.teacherName,
    required this.designation,
    required this.employeeId,
    required this.email,
    required this.phone,
    required this.subject,
    required this.department,
    required this.qualification,
    required this.schoolName,
  });

  final String teacherName;
  final String designation;
  final String employeeId;
  final String email;
  final String phone;
  final String subject;
  final String department;
  final String qualification;
  final String schoolName;

  @override
  Widget build(BuildContext context) {
    final details = <String, String>{
      'Employee ID': employeeId,
      'Email': email,
      'Phone': phone,
      'Subject': subject,
      'Department': department,
      'Qualification': qualification,
      'School': schoolName,
    };
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text('My Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: _boxDecoration(),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 45,
                  backgroundColor: const Color(0xFFEAF0FF),
                  child: Text(
                    teacherName.isEmpty ? 'T' : teacherName[0].toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF2864D7),
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(teacherName,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                if (designation.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(designation,
                      style: const TextStyle(color: Color(0xFF777C84))),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...details.entries.map((entry) => _detail(entry.key, entry.value)),
        ],
      ),
    );
  }

  Widget _detail(String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: _boxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 11, color: Color(0xFF92969E))),
          const SizedBox(height: 4),
          Text(value.isEmpty ? 'Not provided' : value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

BoxDecoration _boxDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFFE5E7EB)),
    );