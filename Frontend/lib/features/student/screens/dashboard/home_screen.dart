import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_localizations.dart';
import '../../../../app/language_provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/storage_service.dart';
import '../announcements/announcements_screen.dart';
import '../attendance/attendance_screen.dart';
import '../exams/exams_screen.dart';
import '../homework/homework_screen.dart';
import '../more/more_screen.dart';
import '../materials/study_materials_screen.dart';
import '../profile/profile_screen.dart';
import '../timetable/timetable_screen.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  int selectedIndex = 0;
  String studentName = 'Student';
  String? className;
  String? schoolName;
  String? profileImage;
  List<Map<String, dynamic>> announcements = [];
  bool announcementsLoading = true;

  String _timeGreeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  Future<void> _openAttendance() async {
    final token = await StorageService.getToken();

    if (!mounted || token == null || token.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentAttendanceScreen(token: token),
      ),
    );
  }

  Future<void> _openHomework() async {
    final token = await StorageService.getToken();

    if (!mounted || token == null || token.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentHomeworkScreen(token: token),
      ),
    );
  }

  Future<void> _openStudyMaterials() async {
    final token = await StorageService.getToken();

    if (!mounted || token == null || token.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentStudyMaterialsScreen(token: token),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _loadStudentProfile();
    _loadAnnouncements();
  }

  Future<void> _loadAnnouncements() async {
    try {
      final response = await ApiService.get('/announcements/student');
      final rows = response['announcements'];
      if (response['success'] != true || rows is! List) return;

      if (!mounted) return;
      setState(() {
        announcements = rows
            .whereType<Map>()
            .map((row) => Map<String, dynamic>.from(row))
            .toList();
      });
    } catch (error) {
      debugPrint('Load home announcements error: $error');
    } finally {
      if (mounted) setState(() => announcementsLoading = false);
    }
  }

  Future<void> _loadStudentProfile() async {
    try {
      final response = await ApiService.get(
        AppConstants.meEndpoint,
      );
      final user = response['user'];
      if (!mounted || user is! Map<String, dynamic>) {
        return;
      }

      setState(() {
        studentName = (user['name'] ?? 'Student').toString();
        className = _optionalValue(user['className']);
        schoolName = _optionalValue(user['schoolName']);
        profileImage = _optionalValue(user['profileImage']);
      });
    } catch (_) {
      // Keep the dashboard usable when the profile request fails.
    }
  }

  String? _optionalValue(dynamic value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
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

      // =========================================================
      // APP BAR
      // =========================================================

      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        titleSpacing: 20,
        title: Row(
          children: [
            Expanded(
              child: Text(
                'Classora',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const StudentProfileScreen(),
                  ),
                );
              },
              child: CircleAvatar(
                radius: 21,
                backgroundColor: Color(0xFFDCE5FA),
                backgroundImage: _profileImageProvider(),
                child: _profileImageProvider() == null
                    ? const Icon(
                        Icons.person,
                        color: Color(0xFF3157C8),
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),

      // =========================================================
      // BODY
      // =========================================================

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            20,
            5,
            20,
            25,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // =================================================
              // GREETING
              // =================================================

              Text(
                _timeGreeting(),
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF687386),
                ),
              ),

              const SizedBox(height: 2),

              Text(
                studentName,
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172033),
                ),
              ),

              const SizedBox(height: 5),

              if (className != null)
                Text(
                  className!,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF3E4758),
                  ),
                ),

              if (className != null && schoolName != null)
                const SizedBox(height: 2),

              if (schoolName != null)
                Text(
                  schoolName!,
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF7C8595),
                  ),
                ),

              const SizedBox(height: 20),

              // =================================================
              // TODAY CARD
              // =================================================

              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFE4E9F1),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.calendar_today_rounded,
                        color: Color(0xFF2874D8),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Today',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Monday, 16 September',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF7A8394),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF2FF),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Text(
                        'School Day',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2874D8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // =================================================
              // STATISTICS
              // =================================================

              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _openAttendance,
                      child: _statCard(
                        icon: Icons.check_circle_rounded,
                        value: '92%',
                        title: t('attendance'),
                        iconColor: const Color(0xFF16A36A),
                        backgroundColor: const Color(0xFFE8F8F1),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        _openHomework();
                      },
                      child: _statCard(
                        icon: Icons.menu_book_rounded,
                        value: '5',
                        title: t('homework'),
                        iconColor: const Color(0xFF2874D8),
                        backgroundColor: const Color(0xFFEAF2FF),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ExamsScreen(),
                          ),
                        );
                      },
                      child: _statCard(
                        icon: Icons.assignment_rounded,
                        value: '2',
                        title: t('exams'),
                        iconColor: const Color(0xFFE24A4A),
                        backgroundColor: const Color(0xFFFFECEC),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              _dashboardActionCard(
                onTap: _openStudyMaterials,
                icon: Icons.folder_outlined,
                title: 'Study Materials',
                description: 'Notes, question papers & references',
                backgroundColor: const Color(0xFFE8F0FF),
                iconBackgroundColor: const Color(0xFF3367D6),
              ),

              const SizedBox(height: 12),

              _dashboardActionCard(
                onTap: _openHomework,
                icon: Icons.assignment_outlined,
                title: 'Homework',
                description: 'View and submit your homework',
                backgroundColor: Colors.white,
                iconBackgroundColor: const Color(0xFFE8F0FF),
                iconColor: const Color(0xFF3367D6),
              ),

              const SizedBox(height: 25),

              // =================================================
              // TIMETABLE HEADER
              // =================================================

              Row(
                children: [
                  Expanded(
                    child: Text(
                      t('timetable'),
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TimetableScreen(),
                        ),
                      );
                    },
                    child: Text(
                      t('view_all'),
                      style: TextStyle(
                        color: Color(0xFF2874D8),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              // =================================================
              // SUBJECTS
              // =================================================

              _subjectCard(
                number: '1',
                time: '08:00 - 08:45',
                subject: 'Mathematics',
                teacher: 'Mr. Kumar',
                room: 'Rm 101',
              ),

              _subjectCard(
                number: '2',
                time: '08:45 - 09:30',
                subject: 'Science',
                teacher: 'Ms. Priya',
                room: 'Rm 102',
              ),

              _subjectCard(
                number: '3',
                time: '09:45 - 10:30',
                subject: 'English',
                teacher: 'Mr. David',
                room: 'Rm 101',
              ),

              _subjectCard(
                number: '4',
                time: '10:30 - 11:15',
                subject: 'Social Science',
                teacher: 'Ms. Latha',
                room: 'Rm 103',
              ),

              const SizedBox(height: 20),

              // =================================================
              // ANNOUNCEMENTS
              // =================================================

              Row(
                children: [
                  Expanded(
                    child: Text(
                      t('announcements'),
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _openAnnouncements,
                    child: Text(
                      t('view_all'),
                      style: TextStyle(
                        color: Color(0xFF2874D8),
                      ),
                    ),
                  ),
                ],
              ),

              if (announcementsLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 18),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (announcements.isEmpty)
                const Text(
                  'No announcements available.',
                  style: TextStyle(color: Color(0xFF747E8F)),
                )
              else
                ...announcements.take(3).map(_announcementCard),
            ],
          ),
        ),
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        backgroundColor: Theme.of(context).cardColor,
        indicatorColor: const Color(0xFFE5EDFF),
        elevation: 5,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });

          if (index == 1) {
            _openAttendance();
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const TimetableScreen(),
              ),
            );
          } else if (index == 3) {
            _openHomework();
          } else if (index == 4) {
            _openExams();
          } else if (index == 5) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MoreScreen(),
              ),
            );
          }
        },
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: t('home'),
          ),
          NavigationDestination(
            icon: Icon(Icons.check_circle_outline_rounded),
            selectedIcon: Icon(Icons.check_circle_rounded),
            label: t('attendance'),
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: t('timetable'),
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: t('homework'),
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment_rounded),
            label: t('exams'),
          ),
          NavigationDestination(
            icon: Icon(Icons.more_horiz_rounded),
            selectedIcon: Icon(Icons.more_horiz_rounded),
            label: t('more'),
          ),
        ],
      ),
    );
  }

  // ===========================================================
  // STAT CARD
  // ===========================================================

  Widget _dashboardActionCard({
    required VoidCallback onTap,
    required IconData icon,
    required String title,
    required String description,
    required Color backgroundColor,
    required Color iconBackgroundColor,
    Color iconColor = Colors.white,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFC9DCFF)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBackgroundColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 27),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Color(0xFF3367D6),
            ),
          ],
        ),
      ),
    );
  }

  void _openExams() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ExamsScreen(),
      ),
    );
  }

  Widget _statCard({
    required IconData icon,
    required String value,
    required String title,
    required Color iconColor,
    required Color backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 14,
        horizontal: 5,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: iconColor,
            size: 22,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: iconColor,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF687386),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================
  // SUBJECT CARD
  // ===========================================================

  Widget _subjectCard({
    required String number,
    required String time,
    required String subject,
    required String teacher,
    required String room,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE4E9F1),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 35,
            height: 35,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFF0F3F8),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              number,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF4E5869),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF8A93A2),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subject,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF20293A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  teacher,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF7A8394),
                  ),
                ),
              ],
            ),
          ),
          Text(
            room,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF7A8394),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================
  // ANNOUNCEMENT CARD
  // ===========================================================

  void _openAnnouncements() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AnnouncementsScreen(),
      ),
    );
  }

  Widget _announcementCard(Map<String, dynamic> announcement) {
    final isSchoolAnnouncement = announcement['sendToAll'] == true;
    final title = announcement['title']?.toString() ?? 'Announcement';
    final description = announcement['message']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE4E9F1),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: _openAnnouncements,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  isSchoolAnnouncement
                      ? Icons.campaign_rounded
                      : Icons.groups_rounded,
                  color: const Color(0xFF2874D8),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF747E8F),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF9AA2AF),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
