import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../core/constants/app_constants.dart';
import '../materials/study_materials_screen.dart';

class StudentHomeworkScreen extends StatefulWidget {
  final String token;

  const StudentHomeworkScreen({
    super.key,
    required this.token,
  });

  @override
  State<StudentHomeworkScreen> createState() =>
      _StudentHomeworkScreenState();
}

class _StudentHomeworkScreenState
    extends State<StudentHomeworkScreen> {

  int selectedTab = 0;
  bool isLoading = true;
  List<dynamic> homework = [];

  @override
  void initState() {
    super.initState();
    loadHomework();
  }

  Future<void> loadHomework() async {
    try {
      final response = await http.get(
        Uri.parse("${AppConstants.baseUrl}/homework/student"),
        headers: {
          "Authorization": "Bearer ${widget.token}",
          "Content-Type": "application/json",
        },
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data["success"] == true) {
        setState(() => homework = data["homework"] ?? []);
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor:
          const Color(0xFFF7F8FC),

      appBar: AppBar(
        backgroundColor:
            const Color(0xFFF7F8FC),

        elevation: 0,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
          ),
          onPressed: () =>
              Navigator.pop(context),
        ),

        centerTitle: true,

        title: const Text(
          "Homework",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),

        child: Column(
          children: [

            // STUDY MATERIALS CARD
            GestureDetector(
              onTap: () {

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        StudentStudyMaterialsScreen(
                      token: widget.token,
                    ),
                  ),
                );
              },

              child: Container(
                width: double.infinity,

                padding:
                    const EdgeInsets.all(14),

                decoration: BoxDecoration(
                  color:
                      const Color(0xFFE8F0FF),

                  borderRadius:
                      BorderRadius.circular(16),

                  border: Border.all(
                    color:
                        const Color(0xFFC9DCFF),
                  ),
                ),

                child: Row(
                  children: [

                    Container(
                      width: 48,
                      height: 48,

                      decoration: BoxDecoration(
                        color:
                            const Color(0xFF3367D6),

                        borderRadius:
                            BorderRadius.circular(10),
                      ),

                      child: const Icon(
                        Icons.folder_outlined,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),

                    const SizedBox(width: 12),

                    const Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [

                          Text(
                            "Study Materials",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          SizedBox(height: 3),

                          Text(
                            "Notes, question papers & references",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons.chevron_right,
                      color:
                          Color(0xFF3367D6),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // TABS
            Row(
              children: [

                Expanded(
                  child: tabButton(
                    "Pending",
                    0,
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: tabButton(
                    "Completed",
                    1,
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: tabButton(
                    "All",
                    2,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            buildHomeworkList(),
          ],
        ),
      ),
    );
  }

  Widget tabButton(
    String title,
    int index,
  ) {

    final selected =
        selectedTab == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedTab = index;
        });
      },

      child: Container(
        height: 48,

        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF3367D6)
              : const Color(0xFFE9ECF3),

          borderRadius:
              BorderRadius.circular(10),
        ),

        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: selected
                  ? Colors.white
                  : Colors.grey.shade700,

              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildHomeworkList() {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(30),
        child: CircularProgressIndicator(),
      );
    }

    if (homework.isEmpty) {
      return const Text("No homework assigned for your class");
    }

    return Column(
      children: [
        ...homework.map((item) {
          final data = Map<String, dynamic>.from(item);
          final dueDate = data["dueDate"]?.toString().split("T").first ?? "";
          final teacherData = data["teacherId"] is Map ? data["teacherId"] as Map : {};
          final teacherName = teacherData["name"]?.toString() ?? "Teacher";
          final description = data["description"]?.toString() ?? "";

          return homeworkCard(
            data["subject"]?.toString() ?? "",
            data["title"]?.toString() ?? "Homework",
            "Due $dueDate",
            teacherName,
            description,
            false,
          );
        }),
      ],
    );
  }

  Widget homeworkCard(
    String subject,
    String title,
    String due,
    String teacherName,
    String description,
    bool completed,
  ) {

    return Container(
      width: double.infinity,

      margin:
          const EdgeInsets.only(bottom: 12),

      padding:
          const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(15),
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          Row(
            children: [

              Expanded(
                child: Text(
                  subject,
                  style: const TextStyle(
                    color:
                        Color(0xFF3367D6),
                    fontSize: 12,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),

              if (completed)
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 20,
                ),
            ],
          ),

          const SizedBox(height: 7),

          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            "Staff: $teacherName",
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.w600,
            ),
          ),

          if (description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black87,
              ),
            ),
          ],

          const SizedBox(height: 8),

          Text(
            due,
            style: TextStyle(
              fontSize: 12,
              color: completed
                  ? Colors.green
                  : Colors.red,
            ),
          ),
        ],
      ),
    );
  }
}