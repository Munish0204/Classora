import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_localizations.dart';
import '../../../../app/language_provider.dart';
import '../../../../core/services/api_service.dart';
import '../../../teacher/providers/mark_provider.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  int selectedTerm = 0;
  bool isLoading = true;
  String? loadError;
  List<StudentMark> marks = [];

  final List<String> terms = const ['Term 1', 'Term 2', 'Final'];

  @override
  void initState() {
    super.initState();
    _loadMarks();
  }

  Future<void> _loadMarks() async {
    try {
      final response = await ApiService.get('/exam-marks/mine');
      final records = response['marks'];
      if (response['success'] != true || records is! List) {
        throw Exception(response['message'] ?? 'Failed to load results');
      }

      final loadedMarks = records.whereType<Map>().map((record) {
        return StudentMark(
          className: record['className']?.toString() ?? '',
          subject: record['subject']?.toString() ?? '',
          examName: record['examName']?.toString() ?? '',
          studentName: record['studentName']?.toString() ?? '',
          rollNumber: record['rollNumber']?.toString() ?? '',
          mark: (record['marksObtained'] as num?)?.toInt() ?? 0,
          maxMarks: (record['maxMarks'] as num?)?.toInt() ?? 0,
        );
      }).toList();

      if (!mounted) return;
      setState(() {
        marks = loadedMarks;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        loadError = error.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
    final total = marks.fold<int>(0, (sum, item) => sum + item.mark);
    final maximum = marks.fold<int>(0, (sum, item) => sum + item.maxMarks);
    final percentage = maximum == 0 ? 0.0 : total / maximum * 100;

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
                if (isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (loadError != null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Column(
                        children: [
                          const Text('Unable to load your results.'),
                          TextButton(onPressed: _loadMarks, child: const Text('Retry')),
                        ],
                      ),
                    ),
                  )
                else if (marks.isEmpty)
                  _emptyResults()
                else ...[
                  _examHeader(marks.first.examName),
                  const SizedBox(height: 10),
                  _subjectMarks(marks),
                  const SizedBox(height: 10),
                  _summary(total, maximum, percentage),
                ],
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

  Widget _emptyResults() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Text(
          'No marks have been published yet.',
          style: TextStyle(color: Color(0xFF667085), fontSize: 14),
        ),
      ),
    );
  }

  Widget _examHeader(String examName) {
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(examName,
                    style: TextStyle(
                        color: Color(0xFF171717),
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text('Published results',
                    style: TextStyle(color: Color(0xFF667085), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _subjectMarks(List<StudentMark> marks) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0xFFE7EAF0))),
      child: Column(
        children: marks.map((mark) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(
              children: [
                Expanded(
                    child: Text('${mark.subject} - ${mark.examName}',
                        style: const TextStyle(
                            color: Color(0xFF3E4652),
                            fontSize: 13,
                            fontWeight: FontWeight.w500))),
                Text('${mark.mark} / ${mark.maxMarks}',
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
