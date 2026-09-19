import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_localizations.dart';
import '../../../../app/language_provider.dart';

import '../materials/study_materials_screen.dart';

class HomeworkScreen extends StatefulWidget {
  const HomeworkScreen({super.key});

  @override
  State<HomeworkScreen> createState() => _HomeworkScreenState();
}

class _HomeworkScreenState extends State<HomeworkScreen> {
  int selectedTab = 0;

  final List<String> tabs = const ['Pending', 'Completed', 'All'];

  final List<Map<String, dynamic>> homeworkList = [
    {
      'subject': 'Mathematics',
      'title': 'Complete Exercise 5.2\n(Q1 - Q10)',
      'due': 'Due Tomorrow',
      'urgent': true,
      'icon': Icons.calculate_outlined,
      'background': Color(0xFFEAF2FF),
      'color': Color(0xFF3574D3),
      'completed': false,
    },
    {
      'subject': 'Science',
      'title': 'Write short notes on\nPhotosynthesis',
      'due': 'Due 18 Sep',
      'urgent': false,
      'icon': Icons.science_outlined,
      'background': Color(0xFFFFF3D9),
      'color': Color(0xFFD89419),
      'completed': false,
    },
    {
      'subject': 'English',
      'title': 'Prepare essay on\n"My Dream"',
      'due': 'Due 20 Sep',
      'urgent': false,
      'icon': Icons.menu_book_outlined,
      'background': Color(0xFFF0E9FF),
      'color': Color(0xFF7255D8),
      'completed': false,
    },
    {
      'subject': 'Computer Science',
      'title': 'Complete practical record',
      'due': 'Due 21 Sep',
      'urgent': false,
      'icon': Icons.computer_outlined,
      'background': Color(0xFFE8F8EE),
      'color': Color(0xFF3B9B63),
      'completed': false,
    },
    {
      'subject': 'Tamil',
      'title': 'Write poem summary',
      'due': 'Due 22 Sep',
      'urgent': false,
      'icon': Icons.language_outlined,
      'background': Color(0xFFFCE8EE),
      'color': Color(0xFFD65C7A),
      'completed': false,
    },
  ];

  List<Map<String, dynamic>> get filteredHomework {
    if (selectedTab == 0) {
      return homeworkList.where((item) => item['completed'] == false).toList();
    }
    if (selectedTab == 1) {
      return homeworkList.where((item) => item['completed'] == true).toList();
    }
    return homeworkList;
  }

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
    final homework = filteredHomework;
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 21,
            color: Color(0xFF202124),
          ),
        ),
        title: Text(
          AppLocalizations.text('homework', language.languageCode),
          style: TextStyle(
            color: Color(0xFF171717),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildStudyMaterialButton(),
          _buildTabs(),
          const SizedBox(height: 14),
          Expanded(
            child: homework.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
                    onRefresh: _refreshHomework,
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      itemCount: homework.length,
                      itemBuilder: (context, index) =>
                          _buildHomeworkCard(homework[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudyMaterialButton() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const StudyMaterialsScreen(),
            ),
          );
        },
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2FF),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: const Color(0xFFD7E5FF)),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFF3574D3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.folder_open_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Study Materials',
                      style: TextStyle(
                        color: Color(0xFF171717),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Notes, question papers & references',
                      style: TextStyle(color: Color(0xFF667085), fontSize: 11),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Color(0xFF3574D3),
                size: 17,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = selectedTab == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => selectedTab = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin:
                    EdgeInsets.only(right: index == tabs.length - 1 ? 0 : 7),
                height: 40,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF3574D3)
                      : const Color(0xFFF1F3F7),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Center(
                  child: Text(
                    tabs[index],
                    style: TextStyle(
                      color:
                          isSelected ? Colors.white : const Color(0xFF6B7280),
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildHomeworkCard(Map<String, dynamic> homework) {
    final completed = homework['completed'] as bool;
    return GestureDetector(
      onTap: () => _showHomeworkDetails(homework),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0xFFE9ECF1)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: homework['background'] as Color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                homework['icon'] as IconData,
                color: homework['color'] as Color,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    homework['subject'] as String,
                    style: const TextStyle(
                      color: Color(0xFF171717),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    homework['title'] as String,
                    style: const TextStyle(
                      color: Color(0xFF596273),
                      fontSize: 14,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 7),
                  _dueBadge(homework, completed),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _toggleHomework(homework),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: completed ? const Color(0xFF3574D3) : Colors.white,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: completed
                        ? const Color(0xFF3574D3)
                        : const Color(0xFFBEC4CD),
                    width: 1.5,
                  ),
                ),
                child: completed
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dueBadge(Map<String, dynamic> homework, bool completed) {
    final urgent = homework['urgent'] as bool;
    final background = completed
        ? const Color(0xFFE8F8EE)
        : urgent
            ? const Color(0xFFFFE6E6)
            : const Color(0xFFF0F2F5);
    final color = completed
        ? const Color(0xFF2F8F58)
        : urgent
            ? const Color(0xFFD64B4B)
            : const Color(0xFF667085);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        completed ? 'Completed' : homework['due'] as String,
        style:
            TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildEmptyState() {
    final message = selectedTab == 0
        ? 'No pending homework'
        : selectedTab == 1
            ? 'No completed homework'
            : 'No homework available';
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FF),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(
              Icons.assignment_outlined,
              size: 40,
              color: Color(0xFF3574D3),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 7),
          const Text(
            'You are all caught up!',
            style: TextStyle(fontSize: 13, color: Color(0xFF7A8392)),
          ),
        ],
      ),
    );
  }

  void _toggleHomework(Map<String, dynamic> homework) {
    setState(() => homework['completed'] = !homework['completed']);
  }

  void _showHomeworkDetails(Map<String, dynamic> homework) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              homework['subject'] as String,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 18),
            Text(
              homework['title'] as String,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
            const SizedBox(height: 20),
            Text(
              homework['due'] as String,
              style: const TextStyle(
                color: Color(0xFF3574D3),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _toggleHomework(homework);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3574D3),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  homework['completed'] as bool
                      ? 'Mark as Pending'
                      : 'Mark as Completed',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refreshHomework() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (mounted) setState(() {});
  }
}
