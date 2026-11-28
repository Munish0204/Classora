import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../core/constants/app_constants.dart';

class StudentAttendanceScreen extends StatefulWidget {
  final String token;

  const StudentAttendanceScreen({
    super.key,
    required this.token,
  });

  @override
  State<StudentAttendanceScreen> createState() =>
      _StudentAttendanceScreenState();
}

class _StudentAttendanceScreenState extends State<StudentAttendanceScreen> {
  bool isLoading = true;

  bool isAbsent = false;
  bool isPresent = false;
  bool isLeave = false;

  int present = 0;
  int absent = 0;
  int leave = 0;

  List<dynamic> attendance = [];

  List<dynamic> get absentAttendance => attendance
      .where((item) => item is Map && item["status"] == "absent")
      .toList();

  List<dynamic> get presentAttendance => attendance
      .where((item) => item is Map && item["status"] == "present")
      .toList();

  @override
  void initState() {
    super.initState();
    loadAttendance();
  }

  Future<void> loadAttendance() async {
    try {
      setState(() {
        isLoading = true;
      });

      final response = await http.get(
        Uri.parse(
          "${AppConstants.baseUrl}/attendance/student",
        ),
        headers: {
          "Authorization": "Bearer ${widget.token}",
          "Content-Type": "application/json",
        },
      );

      debugPrint(
        "ATTENDANCE RESPONSE: ${response.body}",
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        setState(() {
          isAbsent = data["today"]["isAbsent"] ?? false;

          isPresent = data["today"]["isPresent"] ?? false;

          isLeave = data["today"]["isLeave"] ?? false;

          present = data["summary"]["present"] ?? 0;

          absent = data["summary"]["absent"] ?? 0;

          leave = data["summary"]["leave"] ?? 0;

          attendance = data["attendance"] ?? [];
        });
      }
    } catch (e) {
      debugPrint(
        "ATTENDANCE ERROR: $e",
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Unable to load attendance",
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Attendance",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: loadAttendance,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // TODAY STATUS
                    todayStatus(),

                    const SizedBox(height: 20),

                    // SUMMARY
                    const Text(
                      "Attendance Summary",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: summaryCard(
                            "Present",
                            present,
                            Icons.check_circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: summaryCard(
                            "Absent days",
                            absent,
                            Icons.cancel,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: summaryCard(
                            "Leave",
                            leave,
                            Icons.event_busy,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    Text(
                      "Present days (${presentAttendance.length})",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (presentAttendance.isEmpty)
                      const Text(
                        "No present dates",
                        style: TextStyle(color: Colors.grey),
                      )
                    else
                      ...presentAttendance.map(attendanceCard),

                    const SizedBox(height: 25),

                    Text(
                      "Absent days (${absentAttendance.length})",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (absentAttendance.isEmpty)
                      const Text(
                        "No absent dates",
                        style: TextStyle(color: Colors.grey),
                      )
                    else
                      ...absentAttendance.map(attendanceCard),

                    const SizedBox(height: 25),

                    const Text(
                      "Attendance History",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    ...attendance.map(
                      (item) => attendanceCard(item),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget todayStatus() {
    String status = "Not Marked";
    IconData icon = Icons.help_outline;

    if (isAbsent) {
      status = "Absent";
      icon = Icons.cancel;
    } else if (isPresent) {
      status = "Present";
      icon = Icons.check_circle;
    } else if (isLeave) {
      status = "Leave";
      icon = Icons.event_busy;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Text(
            "Today's Attendance",
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 12),
          Icon(
            icon,
            size: 48,
            color: isAbsent
                ? Colors.red
                : isPresent
                    ? Colors.green
                    : Colors.orange,
          ),
          const SizedBox(height: 8),
          Text(
            status,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isAbsent
                  ? Colors.red
                  : isPresent
                      ? Colors.green
                      : Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget summaryCard(
    String title,
    int value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 18,
        horizontal: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: const Color(0xFF3367D6),
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            value.toString(),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget attendanceCard(
    dynamic item,
  ) {
    final status = item["status"] ?? "not_marked";

    String displayStatus = status.toString().toUpperCase();

    Color statusColor;

    if (status == "absent") {
      statusColor = Colors.red;
    } else if (status == "present") {
      statusColor = Colors.green;
    } else {
      statusColor = Colors.orange;
    }

    String date = "";
    String day = "";

    if (item["date"] != null) {
      final parsedDate = DateTime.parse(item["date"].toString());
      const weekdays = [
        "Monday",
        "Tuesday",
        "Wednesday",
        "Thursday",
        "Friday",
        "Saturday",
        "Sunday",
      ];

      date = "${parsedDate.day.toString().padLeft(2, '0')}/"
          "${parsedDate.month.toString().padLeft(2, '0')}/"
          "${parsedDate.year}";
      day = weekdays[parsedDate.weekday - 1];
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.calendar_today_outlined,
            color: Colors.grey,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  day,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Class ${item["standard"] ?? ""} - "
                  "${item["section"] ?? ""}",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              displayStatus,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
