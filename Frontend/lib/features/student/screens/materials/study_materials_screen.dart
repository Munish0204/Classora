import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_localizations.dart';
import '../../../../app/language_provider.dart';

class StudyMaterialsScreen extends StatefulWidget {
  const StudyMaterialsScreen({super.key});

  @override
  State<StudyMaterialsScreen> createState() => _StudyMaterialsScreenState();
}

class _StudyMaterialsScreenState extends State<StudyMaterialsScreen> {
  int selectedTab = 0;
  final List<String> tabs = const ['Notes', 'Question Papers', 'Reference'];
  String selectedClass = 'Class 10';
  String selectedSubject = 'Mathematics';

  final List<Map<String, String>> chapters = const [
    {'chapter': 'Chapter 1', 'title': 'Real Numbers', 'files': '5 files'},
    {'chapter': 'Chapter 2', 'title': 'Polynomials', 'files': '8 files'},
    {
      'chapter': 'Chapter 3',
      'title': 'Pair of Linear Equations',
      'files': '6 files',
    },
    {
      'chapter': 'Chapter 4',
      'title': 'Quadratic Equations',
      'files': '7 files',
    },
    {
      'chapter': 'Chapter 5',
      'title': 'Arithmetic Progressions',
      'files': '4 files',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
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
            color: Color(0xFF202124),
            size: 20,
          ),
        ),
        title: Text(
          AppLocalizations.text('study_materials', language.languageCode),
          style: TextStyle(
            color: Color(0xFF171717),
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildTabs(),
          _buildFilters(),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 25),
              itemCount: chapters.length,
              itemBuilder: (context, index) =>
                  _buildChapterCard(chapters[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: SizedBox(
        height: 40,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: tabs.length,
          itemBuilder: (context, index) {
            final selected = selectedTab == index;
            return GestureDetector(
              onTap: () => setState(() => selectedTab = index),
              child: Container(
                margin: const EdgeInsets.only(right: 7),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF3574D3)
                      : const Color(0xFFF1F3F7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    tabs[index],
                    style: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF687386),
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: _buildDropdown(
              value: selectedClass,
              items: const [
                'Class 8',
                'Class 9',
                'Class 10',
                'Class 11',
                'Class 12'
              ],
              onChanged: (value) {
                if (value != null) setState(() => selectedClass = value);
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildDropdown(
              value: selectedSubject,
              items: const [
                'Mathematics',
                'Science',
                'English',
                'Tamil',
                'Social Science',
                'Computer Science',
              ],
              onChanged: (value) {
                if (value != null) setState(() => selectedSubject = value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFFE0E4EA)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 19),
          style: const TextStyle(
            color: Color(0xFF333A45),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          items: items
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildChapterCard(Map<String, String> chapter) {
    return GestureDetector(
      onTap: () => _openChapter(chapter),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0xFFE8EBEF)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3DD),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.folder_rounded,
                color: Color(0xFFE39522),
                size: 27,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chapter['chapter']!,
                    style:
                        const TextStyle(color: Color(0xFF727B89), fontSize: 11),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    chapter['title']!,
                    style: const TextStyle(
                      color: Color(0xFF171717),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    chapter['files']!,
                    style:
                        const TextStyle(color: Color(0xFF727B89), fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: Color(0xFF7B8491), size: 25),
          ],
        ),
      ),
    );
  }

  void _openChapter(Map<String, String> chapter) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(22),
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
            const SizedBox(height: 20),
            Text(
              chapter['title']!,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 5),
            Text(
              '${chapter['chapter']} • ${chapter['files']}',
              style: const TextStyle(color: Color(0xFF667085), fontSize: 13),
            ),
            const SizedBox(height: 20),
            _materialOption(
                Icons.picture_as_pdf_outlined, 'Study Notes', 'PDF notes'),
            _materialOption(Icons.play_circle_outline_rounded, 'Video Lessons',
                'Video materials'),
            _materialOption(Icons.assignment_outlined, 'Practice Questions',
                'Practice materials'),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _materialOption(IconData icon, String title, String subtitle) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: const Color(0xFFEAF2FF),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: const Color(0xFF3574D3)),
      ),
      title: Text(title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11)),
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }
}
