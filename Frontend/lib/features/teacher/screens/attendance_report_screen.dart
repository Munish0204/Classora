import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants/app_constants.dart';

class AttendanceReportScreen extends StatefulWidget {
  final String standard;
  final String section;
  final String token;

  const AttendanceReportScreen({
    super.key,
    required this.standard,
    required this.section,
    required this.token,
  });

  @override
  State<AttendanceReportScreen> createState() =>
      _AttendanceReportScreenState();
}

class _AttendanceReportScreenState
    extends State<AttendanceReportScreen> {

  bool isLoading = true;

  Map<String, dynamic>? report;

  String selectedDate = "2026-09-22";

  @override
  void initState() {
    super.initState();
    loadReport();
  }

  Future<void> loadReport() async {
    setState(() {
      isLoading = true;
    });

    try {
      final url = Uri.parse(
        "${AppConstants.baseUrl}/attendance/report",
      ).replace(queryParameters: {
        "standard": widget.standard,
        "section": widget.section,
        "date": selectedDate,
      });

      print("REPORT URL: $url");

      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer ${widget.token}",
          "Content-Type": "application/json",
        },
      );

      print("REPORT STATUS: ${response.statusCode}");
      print("REPORT RESPONSE: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data["success"] == true) {

        setState(() {
          report = Map<String, dynamic>.from(
            data["report"],
          );
        });
      } else {
        showMessage(
          data["message"] ?? "Failed to load report",
        );
      }
    } catch (e) {
      print("REPORT ERROR: $e");

      showMessage(
        "Unable to load attendance report",
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  Future<void> selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(selectedDate),
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        selectedDate =
            "${picked.year}-"
            "${picked.month.toString().padLeft(2, '0')}-"
            "${picked.day.toString().padLeft(2, '0')}";
      });

      loadReport();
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

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: const Text(
          "Attendance Reports",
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
          : report == null
              ? const Center(
                  child: Text(
                    "No attendance report available",
                  ),
                )
              : buildReport(),
    );
  }

  Widget buildReport() {
    final total = report!["totalStudents"] ?? 0;
    final present = report!["present"] ?? 0;
    final absent = report!["absent"] ?? 0;
    final percentage =
        report!["attendancePercentage"] ?? 0;

    final List<dynamic> absentStudents =
        report!["absentStudents"] ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Class + Date
          Row(
            children: [

              Expanded(
                child: _infoBox(
                  "Class",
                  "Class ${widget.standard} - ${widget.section}",
                  Icons.school_outlined,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: GestureDetector(
                  onTap: selectDate,
                  child: _infoBox(
                    "Date",
                    selectedDate,
                    Icons.calendar_month_outlined,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Percentage
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),

            child: Column(
              children: [

                const Text(
                  "Attendance Percentage",
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "$percentage%",
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3367D6),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Statistics
          Row(
            children: [

              Expanded(
                child: _statCard(
                  "Total",
                  total.toString(),
                  Icons.people,
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: _statCard(
                  "Present",
                  present.toString(),
                  Icons.check_circle,
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: _statCard(
                  "Absent",
                  absent.toString(),
                  Icons.cancel,
                ),
              ),

            ],
          ),

          const SizedBox(height: 25),

          // Absent students
          const Text(
            "Absent Students",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          if (absentStudents.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),

              child: const Center(
                child: Text(
                  "No absent students",
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ),
            ),

          ...absentStudents.map(
            (student) => _absentStudentCard(student),
          ),
        ],
      ),
    );
  }

  Widget _infoBox(
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),

      child: Row(
        children: [

          Icon(
            icon,
            color: const Color(0xFF3367D6),
            size: 22,
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 15,
        horizontal: 5,
      ),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),

      child: Column(
        children: [

          Icon(
            icon,
            size: 21,
            color: const Color(0xFF3367D6),
          ),

          const SizedBox(height: 7),

          Text(
            value,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _absentStudentCard(
    dynamic student,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),

      child: Row(
        children: [

          CircleAvatar(
            backgroundColor:
                const Color(0xFFFFE5E5),

            child: Text(
              student["name"]
                  .toString()
                  .substring(0, 1)
                  .toUpperCase(),

              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(
                  student["name"] ?? "",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  "Roll No: ${student["rollNumber"] ?? "-"}",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  "Parent: ${student["parentName"] ?? "-"}",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  "Phone: ${student["parentPhone"] ?? "-"}",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF3367D6),
                  ),
                ),
              ],
            ),
          ),

          const Icon(
            Icons.phone_outlined,
            color: Color(0xFF3367D6),
          ),
        ],
      ),
    );
  }
}