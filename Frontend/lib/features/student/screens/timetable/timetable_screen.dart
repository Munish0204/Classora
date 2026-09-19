import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_localizations.dart';
import '../../../../app/language_provider.dart';

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  int selectedDay = 0;

  final List<String> days = const [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  final Map<String, List<Map<String, String>>> timetable = {
    'Monday': [
      _entry('1', '09:00 - 09:45', 'Mathematics', 'Mr. Kumar', 'Room 101'),
      _entry('2', '09:45 - 10:30', 'Science', 'Mrs. Priya', 'Lab 1'),
      _entry('3', '10:45 - 11:30', 'English', 'Ms. Anitha', 'Room 101'),
      _entry(
          '4', '11:30 - 12:15', 'Computer Science', 'Mr. Raj', 'Computer Lab'),
      _entry('5', '01:15 - 02:00', 'Social Science', 'Mr. Arun', 'Room 101'),
      _entry('6', '02:00 - 02:45', 'Tamil', 'Mrs. Meena', 'Room 101'),
    ],
    'Tuesday': [
      _entry('1', '09:00 - 09:45', 'English', 'Ms. Anitha', 'Room 101'),
      _entry('2', '09:45 - 10:30', 'Mathematics', 'Mr. Kumar', 'Room 101'),
      _entry('3', '10:45 - 11:30', 'Tamil', 'Mrs. Meena', 'Room 101'),
      _entry('4', '11:30 - 12:15', 'Science', 'Mrs. Priya', 'Lab 1'),
      _entry('5', '01:15 - 02:00', 'Physical Education', 'Mr. Vijay', 'Ground'),
      _entry(
          '6', '02:00 - 02:45', 'Computer Science', 'Mr. Raj', 'Computer Lab'),
    ],
    'Wednesday': [
      _entry('1', '09:00 - 09:45', 'Science', 'Mrs. Priya', 'Lab 1'),
      _entry('2', '09:45 - 10:30', 'Mathematics', 'Mr. Kumar', 'Room 101'),
      _entry(
          '3', '10:45 - 11:30', 'Computer Science', 'Mr. Raj', 'Computer Lab'),
      _entry('4', '11:30 - 12:15', 'English', 'Ms. Anitha', 'Room 101'),
      _entry('5', '01:15 - 02:00', 'Tamil', 'Mrs. Meena', 'Room 101'),
      _entry('6', '02:00 - 02:45', 'Social Science', 'Mr. Arun', 'Room 101'),
    ],
    'Thursday': [
      _entry(
          '1', '09:00 - 09:45', 'Computer Science', 'Mr. Raj', 'Computer Lab'),
      _entry('2', '09:45 - 10:30', 'English', 'Ms. Anitha', 'Room 101'),
      _entry('3', '10:45 - 11:30', 'Mathematics', 'Mr. Kumar', 'Room 101'),
      _entry('4', '11:30 - 12:15', 'Social Science', 'Mr. Arun', 'Room 101'),
      _entry('5', '01:15 - 02:00', 'Science', 'Mrs. Priya', 'Lab 1'),
      _entry('6', '02:00 - 02:45', 'Tamil', 'Mrs. Meena', 'Room 101'),
    ],
    'Friday': [
      _entry('1', '09:00 - 09:45', 'Tamil', 'Mrs. Meena', 'Room 101'),
      _entry('2', '09:45 - 10:30', 'Science', 'Mrs. Priya', 'Lab 1'),
      _entry('3', '10:45 - 11:30', 'Mathematics', 'Mr. Kumar', 'Room 101'),
      _entry('4', '11:30 - 12:15', 'English', 'Ms. Anitha', 'Room 101'),
      _entry(
          '5', '01:15 - 02:00', 'Computer Science', 'Mr. Raj', 'Computer Lab'),
      _entry('6', '02:00 - 02:45', 'Physical Education', 'Mr. Vijay', 'Ground'),
    ],
    'Saturday': [
      _entry('1', '09:00 - 09:45', 'Mathematics', 'Mr. Kumar', 'Room 101'),
      _entry('2', '09:45 - 10:30', 'Science', 'Mrs. Priya', 'Lab 1'),
      _entry('3', '10:45 - 11:30', 'English', 'Ms. Anitha', 'Room 101'),
    ],
  };

  static Map<String, String> _entry(
    String period,
    String time,
    String subject,
    String teacher,
    String room,
  ) {
    return {
      'period': period,
      'time': time,
      'subject': subject,
      'teacher': teacher,
      'room': room,
    };
  }

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
    final selectedDayName = days[selectedDay];
    final selectedTimetable = timetable[selectedDayName] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        title: Text(
          AppLocalizations.text('timetable', language.languageCode),
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () => setState(() {}),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildClassHeader(),
          const SizedBox(height: 16),
          _buildDaySelector(),
          const SizedBox(height: 18),
          Expanded(
            child: selectedTimetable.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: selectedTimetable.length,
                    itemBuilder: (context, index) => _buildTimetableCard(
                      selectedTimetable[index],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassHeader() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3157C8), Color(0xFF6366F1)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Class 10 - A',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Weekly Class Timetable',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDaySelector() {
    return SizedBox(
      height: 55,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: days.length,
        itemBuilder: (context, index) {
          final isSelected = selectedDay == index;
          return GestureDetector(
            onTap: () => setState(() => selectedDay = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF3157C8) : Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF3157C8)
                      : const Color(0xFFE5E7EB),
                ),
              ),
              child: Center(
                child: Text(
                  days[index],
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF374151),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimetableCard(Map<String, String> item) {
    final subject = item['subject'] ?? '';
    final time = item['time'] ?? '';
    final teacher = item['teacher'] ?? '';
    final room = item['room'] ?? '';
    final period = item['period'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF3FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'PERIOD',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  period,
                  style: const TextStyle(
                    color: Color(0xFF3157C8),
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject,
                  style: const TextStyle(
                    color: Color(0xFF111827),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                _detailRow(Icons.access_time_rounded, time),
                const SizedBox(height: 4),
                _detailRow(Icons.person_outline_rounded, teacher),
                const SizedBox(height: 4),
                _detailRow(Icons.location_on_outlined, room),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 14, color: const Color(0xFF64748B)),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF3FF),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.event_busy_rounded,
                size: 40,
                color: Color(0xFF3157C8),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'No Timetable Available',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'There are no classes scheduled for this day.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
