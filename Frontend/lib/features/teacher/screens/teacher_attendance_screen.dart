import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/app_localizations.dart';
import '../../../app/language_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/storage_service.dart';
import 'attendance_report_screen.dart';

class TeacherAttendanceScreen extends StatefulWidget {
  const TeacherAttendanceScreen({super.key});

  @override
  State<TeacherAttendanceScreen> createState() =>
      _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState
    extends State<TeacherAttendanceScreen> {
  final Color primaryColor = const Color(0xFF315FD5);

  bool isTakeAttendance = true;
  bool isLoading = false;
  bool isSaving = false;
  bool isReportLoading = false;
  Map<String, dynamic>? attendanceReport;

  final TextEditingController searchController =
      TextEditingController();

  DateTime selectedDate = DateTime.now();

  String selectedClass = "1";
  String selectedSection = "A";

  List<Map<String, dynamic>> students = [];

  final List<String> standards = List.generate(
    12,
    (index) => "${index + 1}",
  );

  final List<String> sections = [
    "A",
    "B",
    "C",
    "D",
  ];

  @override
  void initState() {
    super.initState();
    loadStudents();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // API CONFIGURATION
  // ============================================================

  String get baseUrl => AppConstants.baseUrl;

  // ============================================================
  // GET TOKEN
  // ============================================================

  Future<String?> getToken() async {
    return StorageService.getToken();
  }

  // ============================================================
  // LOAD STUDENTS
  // ============================================================

  Future<void> loadStudents() async {
    setState(() {
      isLoading = true;
    });

    try {
      final token = await getToken();

      final response = await http.get(
        Uri.parse(
          "$baseUrl/students/class"
          "?standard=$selectedClass"
          "&section=$selectedSection",
        ),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        setState(() {
          students = List<Map<String, dynamic>>.from(
            data["students"],
          );
        });

        // Load existing attendance for selected date.
        await loadExistingAttendance();
        await loadAbsentDays();
      } else {
        setState(() {
          students = [];
        });
      }
    } catch (e) {
      _showMessage(
        "Unable to load students",
        isError: true,
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> loadAbsentDays() async {
    try {
      final token = await getToken();
      final response = await http.get(
        Uri.parse(
          "$baseUrl/attendance/absent-days"
          "?standard=${Uri.encodeQueryComponent(selectedClass)}"
          "&section=${Uri.encodeQueryComponent(selectedSection)}",
        ),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );
      final data = jsonDecode(response.body);
      if (response.statusCode != 200 || data["success"] != true) return;

      final counts = <String, int>{};
      for (final entry in (data["absentDays"] as List? ?? [])) {
        if (entry is Map) {
          counts[entry["studentId"].toString()] =
              (entry["daysAbsent"] as num?)?.toInt() ?? 0;
        }
      }

      if (!mounted) return;
      setState(() {
        for (final student in students) {
          student["daysAbsent"] = counts[student["_id"].toString()] ?? 0;
        }
      });
    } catch (error) {
      debugPrint("Load absent day counts error: $error");
    }
  }

  // ============================================================
  // LOAD EXISTING ATTENDANCE
  // ============================================================

  Future<void> loadExistingAttendance() async {
    try {
      final token = await getToken();

      final formattedDate =
          DateFormat("yyyy-MM-dd").format(selectedDate);

      final response = await http.get(
        Uri.parse(
          "$baseUrl/attendance"
          "?standard=$selectedClass"
          "&section=$selectedSection"
          "&date=$formattedDate",
        ),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data["success"] == true &&
          data["attendance"] != null) {
        final attendanceList =
            List<Map<String, dynamic>>.from(
          data["attendance"]["students"],
        );

        for (final student in students) {
          final saved = attendanceList.firstWhere(
            (item) =>
                item["studentId"].toString() ==
                student["_id"].toString(),
            orElse: () => {},
          );

          if (saved.isNotEmpty) {
            student["status"] =
                saved["status"] ?? "present";
          } else {
            student["status"] = "present";
          }
        }

        setState(() {});
      } else {
        // New attendance
        for (final student in students) {
          student["status"] = "present";
        }

        setState(() {});
      }
    } catch (e) {
      for (final student in students) {
        student["status"] = "present";
      }

      setState(() {});
    }
  }

  Future<void> loadAttendanceReport() async {
    setState(() {
      isReportLoading = true;
    });

    try {
      final token = await getToken();
      final formattedDate = DateFormat("yyyy-MM-dd").format(selectedDate);
      final response = await http.get(
        Uri.parse(
          "$baseUrl/attendance/report"
          "?standard=$selectedClass"
          "&section=$selectedSection"
          "&date=$formattedDate",
        ),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      final data = jsonDecode(response.body);
      setState(() {
        attendanceReport = response.statusCode == 200 &&
                data["success"] == true
            ? Map<String, dynamic>.from(data["report"])
            : null;
      });
    } catch (_) {
      setState(() {
        attendanceReport = null;
      });
    } finally {
      setState(() {
        isReportLoading = false;
      });
    }
  }

  // ============================================================
  // DATE PICKER
  // ============================================================

  Future<void> selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),

      // Makes the calendar popup compact and native.
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });

      await loadStudents();
    }
  }

  // ============================================================
  // CLASS DROPDOWN
  // ============================================================

  Widget buildClassDropdown() {
    return Expanded(
      child: _dropdownContainer(
        title: "Class",
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selectedClass,
            isExpanded: true,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20,
            ),
            items: standards.map((standard) {
              return DropdownMenuItem(
                value: standard,
                child: Text(
                  "$standard${getStandardSuffix(standard)}",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) async {
              if (value == null) return;

              setState(() {
                selectedClass = value;
              });

              await loadStudents();
            },
          ),
        ),
      ),
    );
  }

  String getStandardSuffix(String standard) {
    switch (standard) {
      case "1":
        return "st";
      case "2":
        return "nd";
      case "3":
        return "rd";
      default:
        return "th";
    }
  }

  // ============================================================
  // SECTION DROPDOWN
  // ============================================================

  Widget buildSectionDropdown() {
    return Expanded(
      child: _dropdownContainer(
        title: "Section",
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selectedSection,
            isExpanded: true,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20,
            ),
            items: sections.map((section) {
              return DropdownMenuItem(
                value: section,
                child: Text(
                  section,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) async {
              if (value == null) return;

              setState(() {
                selectedSection = value;
              });

              await loadStudents();
            },
          ),
        ),
      ),
    );
  }

  // ============================================================
  // DATE CONTAINER
  // ============================================================

  Widget buildDatePicker() {
    return Expanded(
      child: GestureDetector(
        onTap: selectDate,
        child: _dropdownContainer(
          title: "Date",
          child: Row(
            children: [
              Expanded(
                child: Text(
                  DateFormat(
                    "dd MMM yyyy",
                  ).format(selectedDate),
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dropdownContainer({
    required String title,
    required Widget child,
  }) {
    return Container(
      height: 58,
      padding: const EdgeInsets.fromLTRB(
        10,
        4,
        8,
        4,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFE5E8EE),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF8A919D),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }

  // ============================================================
  // SEARCH
  // ============================================================

  List<Map<String, dynamic>> get filteredStudents {
    final query =
        searchController.text.trim().toLowerCase();

    if (query.isEmpty) {
      return students;
    }

    return students.where((student) {
      final name =
          (student["name"] ?? "").toString().toLowerCase();

      return name.contains(query);
    }).toList();
  }

  Widget buildSearchBox() {
    return Container(
      height: 46,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE3E6EC),
        ),
      ),
      child: TextField(
        controller: searchController,
        onChanged: (_) {
          setState(() {});
        },
        decoration: const InputDecoration(
          border: InputBorder.none,
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 21,
            color: Color(0xFF7D8592),
          ),
          hintText: "Search student...",
          hintStyle: TextStyle(
            fontSize: 12,
            color: Color(0xFF8C939E),
          ),
          contentPadding: EdgeInsets.symmetric(
            vertical: 13,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SELECT ALL
  // ============================================================

  bool get allSelected {
    if (students.isEmpty) return false;

    return students.every(
      (student) =>
          (student["status"] ?? "present") == "present",
    );
  }

  void selectAllStudents() {
    setState(() {
      for (final student in students) {
        student["status"] =
            allSelected ? "absent" : "present";
      }
    });
  }

  // ============================================================
  // STUDENT LIST
  // ============================================================

  Widget buildStudentList() {
    final filtered = filteredStudents;

    if (filtered.isEmpty) {
      return Container(
        margin: const EdgeInsets.fromLTRB(
          20,
          10,
          20,
          20,
        ),
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Column(
            children: [
              Icon(
                Icons.person_search_outlined,
                size: 42,
                color: Color(0xFF9AA1AC),
              ),
              SizedBox(height: 8),
              Text(
                "Student not found in this class",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF656D79),
                ),
              ),
              SizedBox(height: 4),
              Text(
                "Try another student name",
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF969DA7),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            20,
            14,
            20,
            8,
          ),
          child: Row(
            children: [
              Text(
                "Students (${students.length})",
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF252C38),
                ),
              ),

              const Spacer(),

              GestureDetector(
                onTap: selectAllStudents,
                child: Row(
                  children: [
                    Container(
                      width: 19,
                      height: 19,
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(4),
                        border: Border.all(
                          color: allSelected
                              ? primaryColor
                              : const Color(0xFFC9CED7),
                          width: 1.5,
                        ),
                        color: allSelected
                            ? primaryColor
                            : Colors.white,
                      ),
                      child: allSelected
                          ? const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      "Select All",
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF565E6A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        ...List.generate(
          filtered.length,
          (index) {
            return buildStudentTile(
              filtered[index],
              index,
            );
          },
        ),
      ],
    );
  }

  // ============================================================
  // STUDENT TILE
  // ============================================================

  Widget buildStudentTile(
    Map<String, dynamic> student,
    int index,
  ) {
    final status =
        student["status"] ?? "present";

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 3,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: const Color(0xFFF0F1F4),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 27,
            child: Text(
              "${index + 1}",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF777F8B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student["name"] ?? "",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF303744),
                  ),
                ),
                Text(
                  AppLocalizations.text(
                    'days_absent',
                    context.read<LanguageProvider>().languageCode,
                  ).replaceFirst('{count}', '${student["daysAbsent"] ?? 0}'),
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFFD85A5A),
                  ),
                ),
                if ((student["parentPhone"] ?? "").toString().isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      callParent(student["parentPhone"].toString());
                    },
                    child: Text(
                      student["parentPhone"].toString(),
                      style: const TextStyle(
                        color: Color(0xFF315FD5),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          GestureDetector(
            onTap: () {
              showStatusMenu(student);
            },
            child: buildStatusBadge(status),
          ),

          const SizedBox(width: 8),

          GestureDetector(
            onTap: () {
              setState(() {
                if (status == "present") {
                  student["status"] = "absent";
                } else {
                  student["status"] = "present";
                }
              });
            },
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: status == "present"
                    ? primaryColor
                    : Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: status == "present"
                      ? primaryColor
                      : const Color(0xFFD0D4DC),
                ),
              ),
              child: status == "present"
                  ? const Icon(
                      Icons.check,
                      size: 14,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> callParent(String phone) async {
    final uri = Uri(
      scheme: "tel",
      path: phone,
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  // ============================================================
  // STATUS BADGE
  // ============================================================

  Widget buildStatusBadge(String status) {
    Color background;
    Color textColor;
    String text;

    switch (status) {
      case "absent":
        background = const Color(0xFFFFE8E8);
        textColor = const Color(0xFFD85A5A);
        text = "Absent";
        break;

      case "leave":
        background = const Color(0xFFFFF0D4);
        textColor = const Color(0xFFD99A2B);
        text = "Leave";
        break;

      default:
        background = const Color(0xFFE5F7ED);
        textColor = const Color(0xFF48A572);
        text = "Present";
    }

    return Container(
      width: 65,
      padding: const EdgeInsets.symmetric(
        vertical: 5,
      ),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  // ============================================================
  // STATUS MENU
  // ============================================================

  void showStatusMenu(
    Map<String, dynamic> student,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  student["name"] ?? "",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 20),

                _statusOption(
                  "Present",
                  Icons.check_circle_outline,
                  const Color(0xFF48A572),
                  () {
                    setState(() {
                      student["status"] = "present";
                    });
                    Navigator.pop(context);
                  },
                ),

                _statusOption(
                  "Absent",
                  Icons.cancel_outlined,
                  const Color(0xFFD85A5A),
                  () {
                    setState(() {
                      student["status"] = "absent";
                    });
                    Navigator.pop(context);
                  },
                ),

                _statusOption(
                  "Leave",
                  Icons.event_busy_outlined,
                  const Color(0xFFD99A2B),
                  () {
                    setState(() {
                      student["status"] = "leave";
                    });
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statusOption(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(
        icon,
        color: color,
      ),
      title: Text(title),
      onTap: onTap,
    );
  }

  // ============================================================
  // SAVE ATTENDANCE
  // ============================================================

  Future<void> saveAttendance() async {
    if (students.isEmpty) {
      _showMessage(
        "No students found",
        isError: true,
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final token = await getToken();

      final attendanceStudents =
          students.map((student) {
        return {
          "studentId": student["_id"],
          "status": student["status"] ?? "present",
        };
      }).toList();

      final response = await http.post(
        Uri.parse("$baseUrl/attendance"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "standard": selectedClass,
          "section": selectedSection,
          "date": DateFormat(
            "yyyy-MM-dd",
          ).format(selectedDate),
          "students": attendanceStudents,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        _showMessage(
          "Attendance saved successfully",
        );
        await loadAbsentDays();
      } else {
        _showMessage(
          data["message"] ??
              "Failed to save attendance",
          isError: true,
        );
      }
    } catch (e) {
      _showMessage(
        "Server connection failed",
        isError: true,
      );
    } finally {
      setState(() {
        isSaving = false;
      });
    }
  }

  // ============================================================
  // MAIN UI
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      body: SafeArea(
        child: Column(
          children: [
            buildHeader(),

            Expanded(
              child: isTakeAttendance
                  ? buildTakeAttendance()
                  : AttendanceReportView(
                      report: attendanceReport,
                      isLoading: isReportLoading,
                      onCallParent: callParent,
                    ),
            ),

          ],
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        18,
        12,
        18,
        10,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 19,
            ),
          ),

          const Expanded(
            child: Center(
              child: Text(
                "Attendance",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),

          const SizedBox(width: 20),
        ],
      ),
    );
  }

  // ============================================================
  // TAKE ATTENDANCE
  // ============================================================

  Widget buildTakeAttendance() {
    return SingleChildScrollView(
      child: Column(
        children: [
          buildTabs(),

          const SizedBox(height: 14),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
            ),
            child: Row(
              children: [
                buildClassDropdown(),

                const SizedBox(width: 8),

                buildSectionDropdown(),

                const SizedBox(width: 8),

                buildDatePicker(),
              ],
            ),
          ),

          const SizedBox(height: 12),

          buildSearchBox(),

          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(30),
              child: CircularProgressIndicator(),
            )
          else
            buildStudentList(),

          Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              12,
              20,
              20,
            ),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed:
                    isSaving ? null : saveAttendance,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(9),
                  ),
                ),
                child: isSaving
                    ? const SizedBox(
                        width: 21,
                        height: 21,
                        child:
                            CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        "Save Attendance",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TABS
  // ============================================================

  Widget buildTabs() {
    return Container(
      height: 38,
      margin: const EdgeInsets.symmetric(
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFEDEFF4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  isTakeAttendance = true;
                });
              },
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isTakeAttendance
                      ? primaryColor
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "Take Attendance",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isTakeAttendance
                        ? Colors.white
                        : const Color(0xFF656D79),
                  ),
                ),
              ),
            ),
          ),

          Expanded(
            child: GestureDetector(
              onTap: () async {
                final token = await getToken();
                if (!mounted || token == null || token.isEmpty) return;

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AttendanceReportScreen(
                      standard: selectedClass,
                      section: selectedSection,
                      token: token,
                    ),
                  ),
                );
              },
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: !isTakeAttendance
                      ? primaryColor
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "View Reports",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: !isTakeAttendance
                        ? Colors.white
                        : const Color(0xFF656D79),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BOTTOM NAVIGATION
  // ============================================================

  Widget buildBottomNavigation() {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Colors.grey.shade200,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceAround,
        children: [
          navItem(
            Icons.home_outlined,
            "Home",
            false,
            onTap: () => Navigator.pop(context),
          ),
          navItem(
            Icons.assignment_outlined,
            "Classes",
            false,
            onTap: () => Navigator.pop(context),
          ),
          navItem(
            Icons.fact_check_rounded,
            "Attendance",
            true,
            onTap: () {},
          ),
          navItem(
            Icons.groups_outlined,
            "Students",
            false,
            onTap: () {},
          ),
          navItem(
            Icons.more_horiz_rounded,
            "More",
            false,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget navItem(
    IconData icon,
    String title,
    bool selected,
    {required VoidCallback onTap}
  ) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 62,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 28,
              color: selected
                  ? primaryColor
                  : const Color(0xFF747C89),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: selected
                      ? primaryColor
                      : const Color(0xFF747C89),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? Colors.red : Colors.green,
      ),
    );
  }
}

// ================================================================
// REPORT VIEW
// ================================================================

class AttendanceReportView extends StatelessWidget {
  const AttendanceReportView({
    required this.report,
    required this.isLoading,
    required this.onCallParent,
    super.key,
  });

  final Map<String, dynamic>? report;
  final bool isLoading;
  final Future<void> Function(String phone) onCallParent;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (report == null) {
      return const Center(
        child: Text(
          "No attendance report for this date",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF656D79),
          ),
        ),
      );
    }

    final absentStudents = List<Map<String, dynamic>>.from(
      (report!["absentStudents"] as List<dynamic>? ?? const [])
          .map((student) => Map<String, dynamic>.from(student)),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _statCard("Total", report!["totalStudents"] ?? 0),
              const SizedBox(width: 8),
              _statCard("Present", report!["present"] ?? 0),
              const SizedBox(width: 8),
              _statCard("Absent", report!["absent"] ?? 0),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "Attendance: ${report!["attendancePercentage"] ?? 0}%",
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF303744),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            "Absent Students",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF252C38),
            ),
          ),
          const SizedBox(height: 10),
          if (absentStudents.isEmpty)
            const Text(
              "No absent students",
              style: TextStyle(color: Color(0xFF656D79)),
            )
          else
            ...absentStudents.map(_absentStudentTile),
        ],
      ),
    );
  }

  Widget _statCard(String title, dynamic value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              "$value",
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFF303744),
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF656D79),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _absentStudentTile(Map<String, dynamic> student) {
    final phone = (student["parentPhone"] ?? "").toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student["name"]?.toString() ?? "Unknown student",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF303744),
                  ),
                ),
                Text(
                  "Parent: ${(student["parentName"] ?? "Not available").toString()}",
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF656D79),
                  ),
                ),
              ],
            ),
          ),
          phone.isNotEmpty
              ? GestureDetector(
                  onTap: () => onCallParent(phone),
                  child: Text(
                    phone,
                    style: const TextStyle(
                      color: Color(0xFF315FD5),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              : const Text(
                  "No parent number",
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8A919D),
                  ),
                ),
        ],
      ),
    );
  }
}