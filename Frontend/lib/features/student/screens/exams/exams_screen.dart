import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_localizations.dart';
import '../../../../app/language_provider.dart';

import '../results/results_screen.dart';

class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key});

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  int selectedTab = 0;
  final List<String> tabs = const ['Upcoming', 'Results', 'Previous Papers'];

  final List<Map<String, dynamic>> upcomingExams = const [
    {
      'title': 'Half Yearly Examination',
      'date': '10 Oct - 25 Oct 2026',
      'subjects': [
        {'name': 'Mathematics', 'date': '10 Oct 2026'},
        {'name': 'Science', 'date': '14 Oct 2026'},
        {'name': 'English', 'date': '18 Oct 2026'},
        {'name': 'Social Science', 'date': '22 Oct 2026'},
        {'name': 'Computer Science', 'date': '25 Oct 2026'},
      ],
    },
    {'title': 'Quarterly Examination', 'date': 'Jan 2027', 'subjects': []},
    {'title': 'Annual Examination', 'date': 'Mar 2027', 'subjects': []},
  ];

  final List<Map<String, String>> previousPapers = const [
    {'title': 'Half Yearly Examination', 'year': '2025'},
    {'title': 'Quarterly Examination', 'year': '2025'},
    {'title': 'Annual Examination', 'year': '2025'},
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
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF202124), size: 20),
        ),
        title: Text(AppLocalizations.text('exams', language.languageCode),
            style: TextStyle(
                color: Color(0xFF171717),
                fontSize: 20,
                fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          _tabs(),
          const SizedBox(height: 10),
          Expanded(
              child: selectedTab == 0 ? _upcomingExams() : _previousPapers()),
        ],
      ),
    );
  }

  Widget _tabs() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final selected = selectedTab == index;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (index == 1) {
                  Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ResultsScreen()));
                } else {
                  setState(() => selectedTab = index);
                }
              },
              child: Container(
                height: 40,
                margin:
                    EdgeInsets.only(right: index == tabs.length - 1 ? 0 : 6),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF3574D3)
                      : const Color(0xFFF0F2F6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    tabs[index],
                    style: TextStyle(
                        color:
                            selected ? Colors.white : const Color(0xFF667085),
                        fontSize: 11,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _upcomingExams() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 5, 16, 25),
      itemCount: upcomingExams.length,
      itemBuilder: (context, index) => _examCard(upcomingExams[index]),
    );
  }

  Widget _examCard(Map<String, dynamic> exam) {
    final subjects = exam['subjects'] as List;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0xFFE7EAF0))),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                    color: const Color(0xFFEAF2FF),
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.calendar_month_rounded,
                    color: Color(0xFF3574D3), size: 21),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(exam['title'] as String,
                        style: const TextStyle(
                            color: Color(0xFF171717),
                            fontSize: 14,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(exam['date'] as String,
                        style: const TextStyle(
                            color: Color(0xFF667085), fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          if (subjects.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: Color(0xFFE9ECF1)),
            ...subjects.map((subject) => _subjectRow(
                subject['name'] as String, subject['date'] as String)),
          ] else
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                  onPressed: () {},
                  child: const Text('View Details',
                      style: TextStyle(color: Color(0xFF3574D3)))),
            ),
        ],
      ),
    );
  }

  Widget _subjectRow(String subject, String date) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 7, color: Color(0xFF7A8494)),
          const SizedBox(width: 12),
          Expanded(
              child: Text(subject,
                  style:
                      const TextStyle(color: Color(0xFF3E4652), fontSize: 13))),
          Text(date,
              style: const TextStyle(color: Color(0xFF7A8494), fontSize: 11)),
        ],
      ),
    );
  }

  Widget _previousPapers() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 5, 16, 25),
      itemCount: previousPapers.length,
      itemBuilder: (context, index) {
        final paper = previousPapers[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: const Color(0xFFE7EAF0))),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                    color: const Color(0xFFEAF2FF),
                    borderRadius: BorderRadius.circular(11)),
                child: const Icon(Icons.description_outlined,
                    color: Color(0xFF3574D3)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(paper['title']!,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(paper['year']!,
                        style: const TextStyle(
                            color: Color(0xFF667085), fontSize: 12)),
                  ],
                ),
              ),
              TextButton(
                  onPressed: () {},
                  child: const Text('View Paper',
                      style:
                          TextStyle(color: Color(0xFF3574D3), fontSize: 11))),
            ],
          ),
        );
      },
    );
  }
}
