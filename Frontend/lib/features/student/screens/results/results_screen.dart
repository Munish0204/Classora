import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_localizations.dart';
import '../../../../app/language_provider.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  int selectedTerm = 0;

  final List<String> terms = const ['Term 1', 'Term 2', 'Final'];

  final List<Map<String, int>> marks = const [
    {'Mathematics': 85},
    {'Science': 78},
    {'English': 88},
    {'Social Science': 82},
    {'Computer Science': 90},
  ];

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
    final total = marks.fold<int>(0, (sum, item) => sum + item.values.first);
    const maximum = 500;
    final percentage = total / maximum * 100;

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
        title: Text(
          AppLocalizations.text('results', language.languageCode),
          style: TextStyle(
              color: Color(0xFF171717),
              fontSize: 20,
              fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          _termTabs(),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 5, 16, 25),
              children: [
                _examHeader(),
                const SizedBox(height: 10),
                _subjectMarks(),
                const SizedBox(height: 10),
                _summary(total, maximum, percentage),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _termTabs() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: List.generate(terms.length, (index) {
          final selected = selectedTerm == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => selectedTerm = index),
              child: Container(
                height: 40,
                margin:
                    EdgeInsets.only(right: index == terms.length - 1 ? 0 : 6),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF3574D3)
                      : const Color(0xFFF0F2F6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    terms[index],
                    style: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF667085),
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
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

  Widget _examHeader() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE7EAF0)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
                color: const Color(0xFFEAF2FF),
                borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.calendar_month_rounded,
                color: Color(0xFF3574D3), size: 22),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Term Examination',
                    style: TextStyle(
                        color: Color(0xFF171717),
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text('September 2026',
                    style: TextStyle(color: Color(0xFF667085), fontSize: 12)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
                color: const Color(0xFFE8F8EE),
                borderRadius: BorderRadius.circular(7)),
            child: const Text('Passed',
                style: TextStyle(
                    color: Color(0xFF3A8C59),
                    fontSize: 10,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _subjectMarks() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0xFFE7EAF0))),
      child: Column(
        children: marks.map((subject) {
          final name = subject.keys.first;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              children: [
                Expanded(
                    child: Text(name,
                        style: const TextStyle(
                            color: Color(0xFF3E4652),
                            fontSize: 13,
                            fontWeight: FontWeight.w500))),
                Text('${subject[name]} / 100',
                    style: const TextStyle(
                        color: Color(0xFF3E4652),
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _summary(int total, int maximum, double percentage) {
    final grade = percentage >= 90
        ? 'A+'
        : percentage >= 80
            ? 'A'
            : percentage >= 70
                ? 'B'
                : percentage >= 60
                    ? 'C'
                    : 'D';
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
          color: const Color(0xFFF1F4F9),
          borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          _summaryRow('Total', '$total / $maximum'),
          const SizedBox(height: 12),
          _summaryRow('Percentage', '${percentage.toStringAsFixed(1)}%'),
          const SizedBox(height: 12),
          _summaryRow('Grade', grade),
        ],
      ),
    );
  }

  Widget _summaryRow(String title, String value) {
    return Row(
      children: [
        Text(title,
            style: const TextStyle(color: Color(0xFF374151), fontSize: 13)),
        const Spacer(),
        Text(value,
            style: const TextStyle(
                color: Color(0xFF374151),
                fontSize: 13,
                fontWeight: FontWeight.w700)),
      ],
    );
  }
}
