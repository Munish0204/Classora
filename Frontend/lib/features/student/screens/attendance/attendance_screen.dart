import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/app_localizations.dart';
import '../../../../app/language_provider.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  int selectedMonthIndex = 8;
  int selectedDay = 16;

  final List<String> months = const [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  final Map<int, String> attendanceStatus = {
    2: 'present',
    3: 'present',
    4: 'present',
    5: 'absent',
    8: 'present',
    9: 'present',
    10: 'present',
    11: 'leave',
    12: 'present',
    15: 'present',
    16: 'present',
    17: 'present',
    18: 'present',
    19: 'absent',
    22: 'present',
    23: 'present',
    24: 'present',
  };

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LanguageProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111827),
        elevation: 0,
        title: Text(
          AppLocalizations.text('attendance', language.languageCode),
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshAttendance,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
          children: [
            _overallSummary(),
            const SizedBox(height: 14),
            _monthDropdown(),
            const SizedBox(height: 14),
            _calendarCard(),
          ],
        ),
      ),
    );
  }

  Widget _overallSummary() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFF0F1F5)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            height: 130,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 122,
                  height: 122,
                  child: CircularProgressIndicator(
                    value: .92,
                    strokeWidth: 12,
                    backgroundColor: const Color(0xFFE7E8EA),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF3EAA70),
                    ),
                  ),
                ),
                const Text(
                  '92%',
                  style: TextStyle(
                    color: Color(0xFF172033),
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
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
                const Text(
                  'Overall Attendance',
                  style: TextStyle(
                    color: Color(0xFF20293A),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  '184 / 200 days',
                  style: TextStyle(
                    color: Color(0xFF687386),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                _legendRow('Present', '184', const Color(0xFF25A85F)),
                _legendRow('Absent', '12', const Color(0xFFD93636)),
                _legendRow('Leave', '4', const Color(0xFFE9A923)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF687386),
                fontSize: 12,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF20293A),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _monthDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: selectedMonthIndex,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          items: months.asMap().entries.map((entry) {
            return DropdownMenuItem<int>(
              value: entry.key,
              child: Text(
                entry.key == selectedMonthIndex ? 'This Month' : entry.value,
                style: const TextStyle(
                  color: Color(0xFF20293A),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                selectedMonthIndex = value;
                selectedDay = 1;
              });
            }
          },
        ),
      ),
    );
  }

  Widget _calendarCard() {
    final month = months[selectedMonthIndex];
    final firstWeekday = DateTime(2024, selectedMonthIndex + 1, 1).weekday % 7;
    final daysInMonth = DateTime(2024, selectedMonthIndex + 2, 0).day;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFF0F1F5)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: selectedMonthIndex == 0
                    ? null
                    : () => setState(() {
                          selectedMonthIndex--;
                          selectedDay = 1;
                        }),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  '$month 2024',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF20293A),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: selectedMonthIndex == 11
                    ? null
                    : () => setState(() {
                          selectedMonthIndex++;
                          selectedDay = 1;
                        }),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                .map(
                  (day) => SizedBox(
                    width: 34,
                    child: Text(
                      day,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF8A93A2),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: firstWeekday + daysInMonth,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 4,
            ),
            itemBuilder: (context, index) {
              if (index < firstWeekday) return const SizedBox.shrink();
              final day = index - firstWeekday + 1;
              final status = attendanceStatus[day];
              final isSelected = day == selectedDay;
              return GestureDetector(
                onTap: () => setState(() => selectedDay = day),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF3E84DD)
                        : _statusColor(status).withValues(alpha: .12),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$day',
                    style: TextStyle(
                      color:
                          isSelected ? Colors.white : const Color(0xFF303746),
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFE9EDF3)),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _calendarLegend('Present', const Color(0xFF25A85F)),
              _calendarLegend('Absent', const Color(0xFFD93636)),
              _calendarLegend('Leave', const Color(0xFFE9A923)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _calendarLegend(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF687386), fontSize: 11),
        ),
      ],
    );
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'present':
        return const Color(0xFF25A85F);
      case 'absent':
        return const Color(0xFFD93636);
      case 'leave':
        return const Color(0xFFE9A923);
      default:
        return const Color(0xFFE5E7EB);
    }
  }

  Future<void> _refreshAttendance() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (mounted) setState(() {});
  }
}
