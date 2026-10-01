import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/app_localizations.dart';
import '../../../app/language_provider.dart';
import 'teacher_more_screen.dart';
import 'students_screen.dart';

class TeacherTimetableScreen extends StatefulWidget {
  const TeacherTimetableScreen({super.key});

  @override
  State<TeacherTimetableScreen> createState() =>
      _TeacherTimetableScreenState();
}

class _TeacherTimetableScreenState
    extends State<TeacherTimetableScreen> {
  int selectedDay = 0;
  bool showMyTimetable = true;

  final Color primaryColor = const Color(0xFF315FD5);

  final List<String> days = [
    "Mon",
    "Tue",
    "Wed",
    "Thu",
    "Fri",
    "Sat",
  ];

  final List<String> dates = [
    "16",
    "17",
    "18",
    "19",
    "20",
    "21",
  ];

  // ---------------------------------------------------------
  // MY TIMETABLE
  // ---------------------------------------------------------

  final Map<String, List<Map<String, String>>> myTimetable = {
    "Mon": [
      {
        "period": "1",
        "time": "08:00 - 08:45",
        "class": "10-A",
        "subject": "Mathematics",
        "room": "Room 101",
      },
      {
        "period": "2",
        "time": "08:45 - 09:30",
        "class": "9-B",
        "subject": "Mathematics",
        "room": "Room 102",
      },
      {
        "period": "3",
        "time": "09:45 - 10:30",
        "class": "10-C",
        "subject": "Mathematics",
        "room": "Room 103",
      },
      {
        "period": "BREAK",
        "time": "10:30 - 10:45",
        "class": "",
        "subject": "Break",
        "room": "",
      },
      {
        "period": "4",
        "time": "10:45 - 11:30",
        "class": "9-A",
        "subject": "Mathematics",
        "room": "Room 104",
      },
      {
        "period": "5",
        "time": "12:00 - 12:45",
        "class": "11-A",
        "subject": "Mathematics",
        "room": "Room 201",
      },
      {
        "period": "6",
        "time": "01:30 - 02:15",
        "class": "11-B",
        "subject": "Mathematics",
        "room": "Room 202",
      },
    ],

    "Tue": [
      {
        "period": "1",
        "time": "08:00 - 08:45",
        "class": "10-B",
        "subject": "Mathematics",
        "room": "Room 105",
      },
      {
        "period": "2",
        "time": "08:45 - 09:30",
        "class": "9-A",
        "subject": "Mathematics",
        "room": "Room 104",
      },
      {
        "period": "3",
        "time": "09:45 - 10:30",
        "class": "11-A",
        "subject": "Mathematics",
        "room": "Room 201",
      },
      {
        "period": "BREAK",
        "time": "10:30 - 10:45",
        "class": "",
        "subject": "Break",
        "room": "",
      },
      {
        "period": "4",
        "time": "10:45 - 11:30",
        "class": "10-C",
        "subject": "Mathematics",
        "room": "Room 103",
      },
      {
        "period": "5",
        "time": "12:00 - 12:45",
        "class": "9-B",
        "subject": "Mathematics",
        "room": "Room 102",
      },
    ],

    "Wed": [
      {
        "period": "1",
        "time": "08:00 - 08:45",
        "class": "11-B",
        "subject": "Mathematics",
        "room": "Room 202",
      },
      {
        "period": "2",
        "time": "08:45 - 09:30",
        "class": "10-A",
        "subject": "Mathematics",
        "room": "Room 101",
      },
      {
        "period": "3",
        "time": "09:45 - 10:30",
        "class": "9-A",
        "subject": "Mathematics",
        "room": "Room 104",
      },
      {
        "period": "BREAK",
        "time": "10:30 - 10:45",
        "class": "",
        "subject": "Break",
        "room": "",
      },
      {
        "period": "4",
        "time": "10:45 - 11:30",
        "class": "10-B",
        "subject": "Mathematics",
        "room": "Room 105",
      },
    ],

    "Thu": [
      {
        "period": "1",
        "time": "08:00 - 08:45",
        "class": "9-B",
        "subject": "Mathematics",
        "room": "Room 102",
      },
      {
        "period": "2",
        "time": "08:45 - 09:30",
        "class": "11-A",
        "subject": "Mathematics",
        "room": "Room 201",
      },
      {
        "period": "3",
        "time": "09:45 - 10:30",
        "class": "10-A",
        "subject": "Mathematics",
        "room": "Room 101",
      },
      {
        "period": "BREAK",
        "time": "10:30 - 10:45",
        "class": "",
        "subject": "Break",
        "room": "",
      },
      {
        "period": "4",
        "time": "10:45 - 11:30",
        "class": "10-C",
        "subject": "Mathematics",
        "room": "Room 103",
      },
    ],

    "Fri": [
      {
        "period": "1",
        "time": "08:00 - 08:45",
        "class": "10-C",
        "subject": "Mathematics",
        "room": "Room 103",
      },
      {
        "period": "2",
        "time": "08:45 - 09:30",
        "class": "10-A",
        "subject": "Mathematics",
        "room": "Room 101",
      },
      {
        "period": "3",
        "time": "09:45 - 10:30",
        "class": "9-B",
        "subject": "Mathematics",
        "room": "Room 102",
      },
      {
        "period": "BREAK",
        "time": "10:30 - 10:45",
        "class": "",
        "subject": "Break",
        "room": "",
      },
      {
        "period": "4",
        "time": "10:45 - 11:30",
        "class": "11-B",
        "subject": "Mathematics",
        "room": "Room 202",
      },
    ],

    "Sat": [
      {
        "period": "1",
        "time": "08:00 - 08:45",
        "class": "9-A",
        "subject": "Mathematics",
        "room": "Room 104",
      },
      {
        "period": "2",
        "time": "08:45 - 09:30",
        "class": "10-B",
        "subject": "Mathematics",
        "room": "Room 105",
      },
      {
        "period": "3",
        "time": "09:45 - 10:30",
        "class": "11-A",
        "subject": "Mathematics",
        "room": "Room 201",
      },
    ],
  };

  // ---------------------------------------------------------
  // ALL CLASSES
  // ---------------------------------------------------------

  final Map<String, List<Map<String, String>>> allClasses = {
    "Mon": [
      {
        "period": "1",
        "time": "08:00 - 08:45",
        "class": "10-A",
        "subject": "Mathematics",
        "teacher": "Ms. Priya",
        "room": "Room 101",
      },
      {
        "period": "2",
        "time": "08:45 - 09:30",
        "class": "9-B",
        "subject": "English",
        "teacher": "Mr. Arun",
        "room": "Room 102",
      },
      {
        "period": "3",
        "time": "09:45 - 10:30",
        "class": "10-C",
        "subject": "Science",
        "teacher": "Ms. Kavya",
        "room": "Room 103",
      },
      {
        "period": "BREAK",
        "time": "10:30 - 10:45",
        "class": "",
        "subject": "Break",
        "teacher": "",
        "room": "",
      },
      {
        "period": "4",
        "time": "10:45 - 11:30",
        "class": "9-A",
        "subject": "Mathematics",
        "teacher": "Ms. Priya",
        "room": "Room 104",
      },
      {
        "period": "5",
        "time": "12:00 - 12:45",
        "class": "11-A",
        "subject": "Physics",
        "teacher": "Mr. Kumar",
        "room": "Room 201",
      },
      {
        "period": "6",
        "time": "01:30 - 02:15",
        "class": "11-B",
        "subject": "Chemistry",
        "teacher": "Ms. Divya",
        "room": "Room 202",
      },
    ],

    "Tue": [
      {
        "period": "1",
        "time": "08:00 - 08:45",
        "class": "10-B",
        "subject": "Mathematics",
        "teacher": "Ms. Priya",
        "room": "Room 105",
      },
      {
        "period": "2",
        "time": "08:45 - 09:30",
        "class": "9-A",
        "subject": "Tamil",
        "teacher": "Mrs. Lakshmi",
        "room": "Room 104",
      },
      {
        "period": "3",
        "time": "09:45 - 10:30",
        "class": "11-A",
        "subject": "Physics",
        "teacher": "Mr. Kumar",
        "room": "Room 201",
      },
      {
        "period": "BREAK",
        "time": "10:30 - 10:45",
        "class": "",
        "subject": "Break",
        "teacher": "",
        "room": "",
      },
      {
        "period": "4",
        "time": "10:45 - 11:30",
        "class": "10-C",
        "subject": "Computer Science",
        "teacher": "Mr. Raj",
        "room": "Lab 1",
      },
    ],

    "Wed": [
      {
        "period": "1",
        "time": "08:00 - 08:45",
        "class": "11-B",
        "subject": "Chemistry",
        "teacher": "Ms. Divya",
        "room": "Room 202",
      },
      {
        "period": "2",
        "time": "08:45 - 09:30",
        "class": "10-A",
        "subject": "Mathematics",
        "teacher": "Ms. Priya",
        "room": "Room 101",
      },
      {
        "period": "3",
        "time": "09:45 - 10:30",
        "class": "9-A",
        "subject": "Science",
        "teacher": "Mr. Arun",
        "room": "Room 104",
      },
      {
        "period": "BREAK",
        "time": "10:30 - 10:45",
        "class": "",
        "subject": "Break",
        "teacher": "",
        "room": "",
      },
      {
        "period": "4",
        "time": "10:45 - 11:30",
        "class": "10-B",
        "subject": "English",
        "teacher": "Mrs. Lakshmi",
        "room": "Room 105",
      },
    ],

    "Thu": [
      {
        "period": "1",
        "time": "08:00 - 08:45",
        "class": "9-B",
        "subject": "English",
        "teacher": "Mr. Arun",
        "room": "Room 102",
      },
      {
        "period": "2",
        "time": "08:45 - 09:30",
        "class": "11-A",
        "subject": "Physics",
        "teacher": "Mr. Kumar",
        "room": "Room 201",
      },
      {
        "period": "3",
        "time": "09:45 - 10:30",
        "class": "10-A",
        "subject": "Mathematics",
        "teacher": "Ms. Priya",
        "room": "Room 101",
      },
      {
        "period": "BREAK",
        "time": "10:30 - 10:45",
        "class": "",
        "subject": "Break",
        "teacher": "",
        "room": "",
      },
      {
        "period": "4",
        "time": "10:45 - 11:30",
        "class": "10-C",
        "subject": "Computer Science",
        "teacher": "Mr. Raj",
        "room": "Lab 1",
      },
    ],

    "Fri": [
      {
        "period": "1",
        "time": "08:00 - 08:45",
        "class": "10-C",
        "subject": "Science",
        "teacher": "Ms. Kavya",
        "room": "Room 103",
      },
      {
        "period": "2",
        "time": "08:45 - 09:30",
        "class": "10-A",
        "subject": "Mathematics",
        "teacher": "Ms. Priya",
        "room": "Room 101",
      },
      {
        "period": "3",
        "time": "09:45 - 10:30",
        "class": "9-B",
        "subject": "Tamil",
        "teacher": "Mrs. Lakshmi",
        "room": "Room 102",
      },
      {
        "period": "BREAK",
        "time": "10:30 - 10:45",
        "class": "",
        "subject": "Break",
        "teacher": "",
        "room": "",
      },
      {
        "period": "4",
        "time": "10:45 - 11:30",
        "class": "11-B",
        "subject": "Chemistry",
        "teacher": "Ms. Divya",
        "room": "Room 202",
      },
    ],

    "Sat": [
      {
        "period": "1",
        "time": "08:00 - 08:45",
        "class": "9-A",
        "subject": "Science",
        "teacher": "Mr. Arun",
        "room": "Room 104",
      },
      {
        "period": "2",
        "time": "08:45 - 09:30",
        "class": "10-B",
        "subject": "English",
        "teacher": "Mrs. Lakshmi",
        "room": "Room 105",
      },
      {
        "period": "3",
        "time": "09:45 - 10:30",
        "class": "11-A",
        "subject": "Mathematics",
        "teacher": "Ms. Priya",
        "room": "Room 201",
      },
    ],
  };

  // ---------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildTabSwitch(),

                    _buildDaySelector(),

                    const SizedBox(height: 10),

                    _buildTimetable(),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // HEADER
  // ---------------------------------------------------------

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 19,
              color: Color(0xFF202735),
            ),
          ),

          const Expanded(
            child: Center(
              child: Text(
                "Timetable",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF202735),
                ),
              ),
            ),
          ),

          const SizedBox(width: 20),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // MY TIMETABLE / ALL CLASSES
  // ---------------------------------------------------------

  Widget _buildTabSwitch() {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 8, 18, 8),
      height: 34,
      decoration: BoxDecoration(
        color: const Color(0xFFEDEFF4),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  showMyTimetable = true;
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  color: showMyTimetable
                      ? primaryColor
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                ),
                alignment: Alignment.center,
                child: Text(
                  "My Timetable",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: showMyTimetable
                        ? Colors.white
                        : const Color(0xFF606875),
                  ),
                ),
              ),
            ),
          ),

          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  showMyTimetable = false;
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  color: !showMyTimetable
                      ? primaryColor
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                ),
                alignment: Alignment.center,
                child: Text(
                  "All Classes",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: !showMyTimetable
                        ? Colors.white
                        : const Color(0xFF606875),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // DAY SELECTOR
  // ---------------------------------------------------------

  Widget _buildDaySelector() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(
          days.length,
          (index) {
            final selected = selectedDay == index;

            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedDay = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 48,
                height: 60,
                decoration: BoxDecoration(
                  color: selected
                      ? primaryColor
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      days[index],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? Colors.white
                            : const Color(0xFF444B58),
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      dates[index],
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? Colors.white
                            : const Color(0xFF252C38),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // TIMETABLE
  // ---------------------------------------------------------

  Widget _buildTimetable() {
    final String day = days[selectedDay];

    final List<Map<String, String>> data = showMyTimetable
        ? (myTimetable[day] ?? [])
        : (allClasses[day] ?? []);

    if (data.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(40),
        child: Text(
          "No classes scheduled",
          style: TextStyle(
            color: Color(0xFF777F8B),
            fontSize: 13,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        children: data.map((item) {
          if (item["period"] == "BREAK") {
            return _buildBreakItem(item);
          }

          return _buildClassItem(item);
        }).toList(),
      ),
    );
  }

  // ---------------------------------------------------------
  // CLASS ITEM
  // ---------------------------------------------------------

  Widget _buildClassItem(Map<String, String> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: const Color(0xFFEDEFF3),
        ),
      ),
      child: Row(
        children: [
          // Period number
          Container(
            width: 35,
            height: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6F8),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              item["period"] ?? "",
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF303744),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item["time"] ?? "",
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF89919D),
                  ),
                ),

                const SizedBox(height: 2),

                Row(
                  children: [
                    Text(
                      item["class"] ?? "",
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF29303C),
                      ),
                    ),

                    const SizedBox(width: 5),

                    Text(
                      item["subject"] ?? "",
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF29303C),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 2),

                if (!showMyTimetable &&
                    item["teacher"] != null)
                  Text(
                    "${item["teacher"]} • ${item["room"]}",
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF858D99),
                    ),
                  )
                else
                  Text(
                    item["room"] ?? "",
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF858D99),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // BREAK
  // ---------------------------------------------------------

  Widget _buildBreakItem(Map<String, String> item) {
    return Container(
      height: 36,
      margin: const EdgeInsets.only(
        top: 2,
        bottom: 8,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F2F6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Break",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF424957),
            ),
          ),

          const SizedBox(width: 18),

          Text(
            item["time"] ?? "",
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF747C88),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // BOTTOM NAVIGATION
  // ---------------------------------------------------------

  Widget _buildBottomNavigation() {
    final language = context.watch<LanguageProvider>();
    String text(String key) =>
        AppLocalizations.text(key, language.languageCode);
    return Container(
      height: 65,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade200,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(
            Icons.home_outlined,
            text('home'),
            false,
          ),

          _navItem(
            Icons.calendar_month_rounded,
            text('timetable'),
            true,
          ),

          _navItem(
            Icons.assignment_outlined,
            text('my_classes'),
            false,
          ),

          _navItem(
            Icons.groups_outlined,
            text('students'),
            false,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const StudentsScreen(),
              ),
            ),
          ),

          _navItem(
            Icons.more_horiz_rounded,
            text('more'),
            false,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const TeacherMoreScreen(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem(
    IconData icon,
    String title,
    bool selected, {
    VoidCallback? onTap,
  }
  ) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 60,
        child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 21,
            color: selected
                ? primaryColor
                : const Color(0xFF727A87),
          ),

          const SizedBox(height: 3),

          Text(
            title,
            style: TextStyle(
              fontSize: 9,
              fontWeight:
                  selected ? FontWeight.w700 : FontWeight.w500,
              color: selected
                  ? primaryColor
                  : const Color(0xFF727A87),
            ),
          ),
        ],
        ),
      ),
    );
  }
}