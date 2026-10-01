import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants/app_constants.dart';
import '../../../core/services/storage_service.dart';
import 'exam_marks_screen.dart';
import 'study_materials_screen.dart';
import 'teacher_attendance_screen.dart';
import 'teacher_timetable_screen.dart';

class TeacherHomeScreen extends StatefulWidget {
  const TeacherHomeScreen({super.key});

  @override
  State<TeacherHomeScreen> createState() => _TeacherHomeScreenState();
}

class _TeacherHomeScreenState extends State<TeacherHomeScreen> {
  int selectedIndex = 0;
  String teacherName = 'Teacher';

  final Color primaryColor = const Color(0xFF3157D5);

  @override
  void initState() {
    super.initState();
    _loadTeacherName();
  }

  Future<void> _loadTeacherName() async {
    final name = await StorageService.getUserName();
    if (mounted && name != null && name.trim().isNotEmpty) {
      setState(() => teacherName = name.trim());
    }
  }

  Future<void> _openHomework() async {
    final token = await StorageService.getToken();
    if (!mounted || token == null || token.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HomeworkScreen(token: token)),
    );
  }

  Future<void> _openStudyMaterials() async {
    final token = await StorageService.getToken();
    if (!mounted || token == null || token.isEmpty) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudyMaterialsScreen(token: token),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FC),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 18),
                    _buildDateCard(),
                    const SizedBox(height: 14),
                    _buildSummaryCards(),
                    const SizedBox(height: 25),
                    _buildStudyMaterialsCard(),
                    const SizedBox(height: 25),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            "Today's Schedule",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF252C38),
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TeacherTimetableScreen(),
                            ),
                          ),
                          child: Text(
                            'View All',
                            style: TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    _scheduleItem('08:00 - 08:45', '10-A', 'Mathematics', 'Room 101'),
                    _scheduleItem('08:45 - 09:30', '9-B', 'Mathematics', 'Room 102'),
                    _scheduleItem('10:30 - 11:15', '10-C', 'Mathematics', 'Room 103'),
                    _scheduleItem('12:00 - 12:45', '', 'Staff Meeting', 'Staff Room', meeting: true),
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

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_greeting(), style: const TextStyle(fontSize: 16, color: Color(0xFF4E5664))),
              const SizedBox(height: 2),
              Text(
                teacherName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Color(0xFF202735)),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () {},
          icon: Icon(Icons.notifications_none_rounded, size: 28, color: primaryColor),
        ),
        const CircleAvatar(
          radius: 25,
          backgroundImage: NetworkImage('https://randomuser.me/api/portraits/women/44.jpg'),
        ),
      ],
    );
  }

  Widget _buildDateCard() {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE9ECF2))),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: const Color(0xFFEAF0FF), borderRadius: BorderRadius.circular(8)),
            child: Icon(Icons.calendar_month_rounded, color: primaryColor, size: 21),
          ),
          const SizedBox(width: 10),
          const Text('Mon, 16 Sep 2024', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF394150))),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: const Color(0xFFF0F4FF), borderRadius: BorderRadius.circular(8)),
            child: Text('Today', style: TextStyle(color: primaryColor, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Row(
      children: [
        _summaryCard(Icons.school_outlined, '4', 'My Classes', const Color(0xFFEFFAF4), const Color(0xFF3FA66B)),
        const SizedBox(width: 8),
        _summaryCard(Icons.groups_2_outlined, '12', 'Total Students', const Color(0xFFEEF3FF), const Color(0xFF4268D5)),
        const SizedBox(width: 8),
        _summaryCard(Icons.description_outlined, '3', 'Pending HW', const Color(0xFFFFF0F0), const Color(0xFFD95C5C)),
        const SizedBox(width: 8),
        _summaryCard(Icons.fact_check_outlined, '0', 'Pending Attendance', const Color(0xFFFFF5E8), const Color(0xFFD88A24)),
      ],
    );
  }

  Widget _buildStudyMaterialsCard() {
    return GestureDetector(
      onTap: _openStudyMaterials,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F0FF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFC9DCFF)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF3367D6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.folder_outlined,
                color: Colors.white,
                size: 27,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Study Materials',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'My Materials, Shared, Favorites & Upload',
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
              color: Color(0xFF3367D6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCard(IconData icon, String value, String title, Color background, Color iconColor) {
    return Expanded(
      child: Container(
        height: 112,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(11)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 23, color: iconColor),
            const SizedBox(height: 5),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF343B48))),
            FittedBox(fit: BoxFit.scaleDown, child: Text(title, maxLines: 1, style: const TextStyle(fontSize: 10, color: Color(0xFF737A87)))),
          ],
        ),
      ),
    );
  }

  Widget _scheduleItem(String time, String className, String subject, String room, {bool meeting = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 11),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFEDF0F4))),
      child: Row(
        children: [
          SizedBox(width: 78, child: Text(time, style: const TextStyle(fontSize: 11, color: Color(0xFF7D8592)))),
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(color: const Color(0xFFF1F3F8), borderRadius: BorderRadius.circular(9)),
            child: Icon(meeting ? Icons.groups_outlined : Icons.calculate_outlined, color: meeting ? const Color(0xFF657080) : primaryColor, size: 20),
          ),
          const SizedBox(width: 9),
          if (!meeting) ...[
            Container(width: 39, height: 30, alignment: Alignment.center, decoration: BoxDecoration(color: const Color(0xFFF5F6F8), borderRadius: BorderRadius.circular(8)), child: Text(className, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
            const SizedBox(width: 9),
          ],
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(subject, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF303745))), const SizedBox(height: 2), Text(room, style: const TextStyle(fontSize: 12, color: Color(0xFF858C98)))])),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      height: 72,
      decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.grey.shade200))),
      child: Row(
        children: [
          _navItem(Icons.home_rounded, 'Home', 0),
          _navItem(Icons.assignment_outlined, 'Homework', 1),
          _navItem(Icons.school_outlined, 'Exams', 2),
          _navItem(Icons.fact_check_outlined, 'Attendance', 3),
          _navItem(Icons.groups_outlined, 'Students', 4),
          _navItem(Icons.more_horiz_rounded, 'More', 5),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    return Expanded(
      child: InkWell(
        onTap: () {
          if (index == 2) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ExamMarksScreen()));
            return;
          }
          if (index == 3) {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const TeacherAttendanceScreen()));
            return;
          }
          if (index == 1) {
            _openHomework();
            return;
          }
          setState(() => selectedIndex = index);
        },
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 27, color: selectedIndex == index ? primaryColor : const Color(0xFF747C89)),
          const SizedBox(height: 4),
          FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, style: TextStyle(fontSize: 11, fontWeight: selectedIndex == index ? FontWeight.w700 : FontWeight.w500, color: selectedIndex == index ? primaryColor : const Color(0xFF747C89)))),
        ]),
      ),
    );
  }
}

class HomeworkScreen extends StatefulWidget {
  final String token;

  const HomeworkScreen({
    super.key,
    required this.token,
  });

  @override
  State<HomeworkScreen> createState() => _HomeworkScreenState();
}

class _HomeworkScreenState extends State<HomeworkScreen>
    with SingleTickerProviderStateMixin {

  late TabController tabController;

  String selectedClass = "10-A";
  String selectedSubject = "Mathematics";

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  DateTime? dueDate;

  PlatformFile? selectedFile;

  bool isLoading = false;
  bool isAssignedLoading = false;
  List<dynamic> assignedHomework = [];
  List<dynamic> pastHomework = [];

  @override
  void initState() {
    super.initState();

    tabController = TabController(
      length: 3,
      vsync: this,
    );
    loadAssignedHomework();
  }

  Future<void> loadAssignedHomework() async {
    setState(() => isAssignedLoading = true);
    try {
      final response = await http.get(
        Uri.parse("${AppConstants.baseUrl}/homework/teacher"),
        headers: {"Authorization": "Bearer ${widget.token}"},
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data["success"] == true) {
        final homeworkList = (data["homework"] as List? ?? []).map((item) {
          return Map<String, dynamic>.from(item as Map);
        }).toList();

        final now = DateTime.now();
        final active = <Map<String, dynamic>>[];
        final past = <Map<String, dynamic>>[];

        for (final item in homeworkList) {
          final dueDateText = item["dueDate"]?.toString();
          if (dueDateText == null || dueDateText.isEmpty) {
            active.add(item);
            continue;
          }

          try {
            final dueDate = DateTime.parse(dueDateText);
            if (dueDate.isBefore(now)) {
              past.add(item);
            } else {
              active.add(item);
            }
          } catch (_) {
            active.add(item);
          }
        }

        setState(() {
          assignedHomework = active;
          pastHomework = past;
        });
      }
    } catch (_) {
      // Keep the tab usable when the server is unavailable.
    } finally {
      if (mounted) setState(() => isAssignedLoading = false);
    }
  }

  @override
  void dispose() {
    tabController.dispose();
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> pickFile() async {

    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        "pdf",
        "jpg",
        "jpeg",
        "png",
        "doc",
        "docx",
      ],
    );

    if (result.isNotEmpty) {
      setState(() {
        selectedFile = result.first;
      });
    }
  }

  Future<void> selectDueDate() async {

    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        dueDate = picked;
      });
    }
  }

  Future<void> assignHomework() async {

    if (titleController.text.trim().isEmpty) {
      showMessage("Enter homework title");
      return;
    }

    if (descriptionController.text.trim().isEmpty) {
      showMessage("Enter homework description");
      return;
    }

    if (dueDate == null) {
      showMessage("Select due date");
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {

      final request =
          http.MultipartRequest(
        "POST",
        Uri.parse(
          "${AppConstants.baseUrl}/homework",
        ),
      );

      request.headers["Authorization"] =
          "Bearer ${widget.token}";

      request.fields["className"] =
          selectedClass;

      request.fields["subject"] =
          selectedSubject;

      request.fields["title"] =
          titleController.text.trim();

      request.fields["description"] =
          descriptionController.text.trim();

      request.fields["dueDate"] =
          dueDate!.toIso8601String();

      if (selectedFile != null &&
          selectedFile!.path != null) {

        request.files.add(
          await http.MultipartFile.fromPath(
            "attachment",
            selectedFile!.path!,
          ),
        );
      }

      final response = await request.send();

      final responseBody =
          await response.stream.bytesToString();

      final data = jsonDecode(responseBody);

      if (response.statusCode == 200 ||
          response.statusCode == 201) {

        showMessage(
          "Homework assigned successfully",
        );

        titleController.clear();
        descriptionController.clear();

        setState(() {
          selectedFile = null;
          dueDate = null;
        });

        await loadAssignedHomework();
        if (mounted) {
          tabController.animateTo(1);
        }

      } else {

        showMessage(
          data["message"] ??
              "Failed to assign homework",
        );
      }

    } catch (e) {

      showMessage(
        "Unable to connect to server",
      );

      debugPrint(
        "HOMEWORK ERROR: $e",
      );

    } finally {

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  void showMessage(String message) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        elevation: 0,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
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

      body: Column(
        children: [

          Container(
            margin: const EdgeInsets.symmetric(
              horizontal: 18,
            ),

            height: 48,

            decoration: BoxDecoration(
              color: const Color(0xFFE9ECF3),
              borderRadius:
                  BorderRadius.circular(10),
            ),

            child: TabBar(
              controller: tabController,

              isScrollable: false,
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorPadding: const EdgeInsets.all(4),
              labelPadding: EdgeInsets.zero,

              indicator: BoxDecoration(
                color: const Color(0xFF3367D6),
                borderRadius: BorderRadius.circular(10),
              ),

              labelColor: Colors.white,

              unselectedLabelColor:
                  Colors.grey.shade700,

              dividerColor: Colors.transparent,

              tabs: const [
                Tab(text: "Create"),
                Tab(text: "Assigned"),
                Tab(text: "Past"),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: TabBarView(
              controller: tabController,

              children: [
                buildCreateTab(),
                buildAssignedTab(),
                buildPastTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCreateTab() {

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [

          const Text(
            "Class",
            style: TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 6),

          dropdownBox(
            value: selectedClass,
            items: const [
              "1-A",
              "2-A",
              "3-A",
              "4-A",
              "5-A",
              "6-A",
              "7-A",
              "8-A",
              "9-A",
              "10-A",
              "11-A",
              "12-A",
            ],
            onChanged: (value) {
              setState(() {
                selectedClass = value!;
              });
            },
          ),

          const SizedBox(height: 15),

          const Text(
            "Subject",
            style: TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 6),

          dropdownBox(
            value: selectedSubject,
            items: const [
              "Mathematics",
              "English",
              "Science",
              "Physics",
              "Chemistry",
              "Biology",
              "Computer Science",
            ],
            onChanged: (value) {
              setState(() {
                selectedSubject = value!;
              });
            },
          ),

          const SizedBox(height: 15),

          const Text(
            "Title",
            style: TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 6),

          textField(
            controller: titleController,
            hint: "Enter homework title",
          ),

          const SizedBox(height: 15),

          const Text(
            "Description",
            style: TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 6),

          textField(
            controller: descriptionController,
            hint: "Enter instructions...",
            maxLines: 4,
          ),

          const SizedBox(height: 15),

          const Text(
            "Due Date",
            style: TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 6),

          GestureDetector(
            onTap: selectDueDate,

            child: Container(
              height: 52,

              padding:
                  const EdgeInsets.symmetric(
                horizontal: 15,
              ),

              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: Colors.grey.shade300,
                ),
                borderRadius:
                    BorderRadius.circular(10),
              ),

              child: Row(
                children: [

                  Expanded(
                    child: Text(
                      dueDate == null
                          ? "Select due date"
                          : "${dueDate!.day}/"
                            "${dueDate!.month}/"
                            "${dueDate!.year}",
                    ),
                  ),

                  const Icon(
                    Icons.calendar_month_outlined,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 15),

          const Text(
            "Attachments (Optional)",
            style: TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 6),

          GestureDetector(
            onTap: pickFile,

            child: Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.all(18),

              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: Colors.grey.shade300,
                ),
                borderRadius:
                    BorderRadius.circular(10),
              ),

              child: Column(
                children: [

                  const Icon(
                    Icons.add,
                    color: Color(0xFF3367D6),
                  ),

                  Text(
                    selectedFile == null
                        ? "Add File"
                        : selectedFile!.name,

                    style: const TextStyle(
                      color: Color(0xFF3367D6),
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 3),

                  const Text(
                    "PDF, Image, Doc, etc.",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 54,

            child: ElevatedButton(
              onPressed:
                  isLoading
                      ? null
                      : assignHomework,

              style: ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xFF3367D6),

                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(10),
                ),
              ),

              child: isLoading
                  ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                  : const Text(
                      "Assign Homework",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget buildAssignedTab() {
    if (isAssignedLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (assignedHomework.isEmpty) {
      return const Center(child: Text("No assigned homework"));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(18),
      itemCount: assignedHomework.length,
      itemBuilder: (_, index) {
        final item = Map<String, dynamic>.from(assignedHomework[index]);
        return homeworkSummaryCard(item);
      },
    );
  }

  Widget homeworkSummaryCard(Map<String, dynamic> item, {bool isPast = false}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(item["title"]?.toString() ?? "Homework"),
        subtitle: Text(
          "${item["subject"] ?? ""}  •  ${isPast ? "Completed / Due" : "Due"} ${item["dueDate"]?.toString().split("T").first ?? ""}",
        ),
        trailing: Text(item["className"]?.toString() ?? ""),
      ),
    );
  }

  Widget buildPastTab() {
    if (isAssignedLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (pastHomework.isEmpty) {
      return const Center(child: Text("No past homework"));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(18),
      itemCount: pastHomework.length,
      itemBuilder: (_, index) {
        final item = Map<String, dynamic>.from(pastHomework[index]);
        return homeworkSummaryCard(item, isPast: true);
      },
    );
  }

  Widget dropdownBox({
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {

    return Container(
      height: 52,

      padding:
          const EdgeInsets.symmetric(
        horizontal: 12,
      ),

      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: Colors.grey.shade300,
        ),
        borderRadius:
            BorderRadius.circular(10),
      ),

      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: items.map(
            (item) {
              return DropdownMenuItem(
                value: item,
                child: Text(item),
              );
            },
          ).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget textField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {

    return TextField(
      controller: controller,
      maxLines: maxLines,

      decoration: InputDecoration(
        hintText: hint,

        filled: true,
        fillColor: Colors.white,

        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(10),

          borderSide:
              BorderSide(
            color: Colors.grey.shade300,
          ),
        ),

        enabledBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(10),

          borderSide:
              BorderSide(
            color: Colors.grey.shade300,
          ),
        ),
      ),
    );
  }
}