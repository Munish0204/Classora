import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/services/api_service.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key, this.initialClass = '1-A'});

  final String initialClass;

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  final List<String> standards = List.generate(12, (index) => '${index + 1}');
  final List<String> sections = const ['A', 'B', 'C', 'D'];
  final TextEditingController searchController = TextEditingController();

  late String selectedStandard;
  late String selectedSection;
  String searchText = '';
  bool isLoading = true;
  bool isRefreshing = false;
  List<Map<String, dynamic>> students = [];
  Timer? refreshTimer;
  int requestId = 0;

  String get selectedClass => '$selectedStandard-$selectedSection';

  @override
  void initState() {
    super.initState();
    final parts = widget.initialClass.split('-');
    selectedStandard = standards.contains(parts.first) ? parts.first : '1';
    selectedSection = parts.length > 1 && sections.contains(parts[1])
        ? parts[1]
        : 'A';
    loadStudents();
    refreshTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!isLoading && !isRefreshing) loadStudents(silent: true);
    });
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadStudents({bool silent = false}) async {
    final currentRequest = ++requestId;
    setState(() {
      if (silent) {
        isRefreshing = true;
      } else {
        isLoading = true;
      }
    });

    try {
      final encodedClass = Uri.encodeQueryComponent(selectedClass);
      final response = await ApiService.get(
        '/students/by-class?className=$encodedClass',
      );
      final studentList = response['students'];
      if (response['success'] != true || studentList is! List) {
        throw Exception(response['message'] ?? 'Failed to load students');
      }

      if (!mounted || currentRequest != requestId) return;
      setState(() {
        students = studentList.whereType<Map>().map((student) {
          return Map<String, dynamic>.from(student);
        }).toList();
      });
    } catch (error) {
      if (mounted && currentRequest == requestId) {
        debugPrint('Load students error: $error');
        if (!silent) showMessage('Unable to load students');
      }
    } finally {
      if (mounted && currentRequest == requestId) {
        setState(() {
          isLoading = false;
          isRefreshing = false;
        });
      }
    }
  }

  Future<void> changeClass(String? value) async {
    if (value == null) return;
    setState(() {
      selectedStandard = value;
      students = [];
      searchText = '';
      searchController.clear();
    });
    await loadStudents();
  }

  Future<void> changeSection(String? value) async {
    if (value == null) return;
    setState(() {
      selectedSection = value;
      students = [];
      searchText = '';
      searchController.clear();
    });
    await loadStudents();
  }

  List<Map<String, dynamic>> get filteredStudents {
    final query = searchText.trim().toLowerCase();
    if (query.isEmpty) return students;
    return students.where((student) {
      final name = student['name']?.toString().toLowerCase() ?? '';
      final roll = student['rollNumber']?.toString().toLowerCase() ?? '';
      return name.contains(query) || roll.contains(query);
    }).toList();
  }

  int get presentCount => students.where((student) =>
      student['attendanceStatus'] == 'present').length;
  int get absentCount => students.where((student) =>
      student['attendanceStatus'] == 'absent').length;
  int get leaveCount => students.where((student) =>
      student['attendanceStatus'] == 'leave').length;

  String _standardLabel(String standard) {
    switch (standard) {
      case '1':
        return '1st';
      case '2':
        return '2nd';
      case '3':
        return '3rd';
      default:
        return '${standard}th';
    }
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleStudents = filteredStudents;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Color(0xFF202124), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          'My Students',
          style: TextStyle(
            color: Color(0xFF151515),
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: Row(
                children: [
                  Expanded(
                    child: _selector(
                      label: 'Class',
                      value: selectedStandard,
                      items: standards,
                      display: _standardLabel,
                      onChanged: changeClass,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _selector(
                      label: 'Section',
                      value: selectedSection,
                      items: sections,
                      onChanged: changeSection,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Row(
                children: [
                  _statCard(students.length.toString(), 'Students',
                      const Color(0xFFEAF1FF), const Color(0xFF3164D8)),
                  const SizedBox(width: 7),
                  _statCard(presentCount.toString(), 'Present',
                      const Color(0xFFE8F8EF), const Color(0xFF29945A)),
                  const SizedBox(width: 7),
                  _statCard(absentCount.toString(), 'Absent',
                      const Color(0xFFFFEAEA), const Color(0xFFE24A4A)),
                  const SizedBox(width: 7),
                  _statCard(leaveCount.toString(), 'On Leave',
                      const Color(0xFFFFF3DD), const Color(0xFFE59B26)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: TextField(
                controller: searchController,
                onChanged: (value) => setState(() => searchText = value),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.search, size: 20),
                  hintText: 'Search student...',
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE3E5EA)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFE3E5EA)),
                  ),
                ),
              ),
            ),
            if (isRefreshing)
              const LinearProgressIndicator(
                minHeight: 2,
                color: Color(0xFF3164D8),
              ),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : visibleStudents.isEmpty
                      ? _emptyState()
                      : RefreshIndicator(
                          onRefresh: loadStudents,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(12, 6, 12, 20),
                            itemCount: visibleStudents.length,
                            itemBuilder: (context, index) => _studentCard(
                              index + 1,
                              visibleStudents[index],
                            ),
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _selector({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    String Function(String)? display,
  }) {
    return Container(
      height: 70,
      padding: const EdgeInsets.fromLTRB(12, 7, 8, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE1E3E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF888E98))),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                items: items.map((item) => DropdownMenuItem(
                  value: item,
                  child: Text(display?.call(item) ?? item),
                )).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String value, String label, Color background, Color color) {
    return Expanded(
      child: Container(
        height: 65,
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 7),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(value, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF747982), fontSize: 9)),
          ],
        ),
      ),
    );
  }

  Widget _studentCard(int index, Map<String, dynamic> student) {
    final name = student['name']?.toString() ?? '';
    final roll = student['rollNumber']?.toString() ?? '';
    final status = student['attendanceStatus']?.toString() ?? 'present';
    final statusColor = status == 'absent'
        ? const Color(0xFFE24A4A)
        : status == 'leave'
            ? const Color(0xFFE59B26)
            : const Color(0xFF29945A);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      child: ListTile(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => StudentDetailsScreen(student: student),
          ),
        ),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFEAF0FF),
          child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
              style: const TextStyle(color: Color(0xFF3164D8))),
        ),
        title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('No. $index  ·  Roll $roll'),
        trailing: Text(status, style: TextStyle(color: statusColor, fontSize: 12)),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.people_outline, size: 52, color: Color(0xFF9DA3AC)),
          const SizedBox(height: 12),
          const Text('No students found',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 5),
          Text(
            searchText.isEmpty
                ? 'No students are assigned to $selectedClass'
                : 'Try another student name',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Color(0xFF9CA1A9)),
          ),
        ],
      ),
    );
  }
}

class StudentDetailsScreen extends StatelessWidget {
  const StudentDetailsScreen({super.key, required this.student});

  final Map<String, dynamic> student;

  @override
  Widget build(BuildContext context) {
    final name = student['name']?.toString() ?? '';
    final details = <String, String>{
      'Class': student['className']?.toString() ?? '',
      'Section': student['section']?.toString() ?? '',
      'Roll Number': student['rollNumber']?.toString() ?? '',
      'Email': student['email']?.toString() ?? '',
      'Phone': student['phone']?.toString() ?? '',
      'Parent': student['parentName']?.toString() ?? '',
      'Parent Phone': student['parentPhone']?.toString() ?? '',
    };

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text('Student Details'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: const Color(0xFFEAF0FF),
                  child: Text(
                    name.isEmpty ? '?' : name[0].toUpperCase(),
                    style: const TextStyle(color: Color(0xFF3164D8), fontSize: 26),
                  ),
                ),
                const SizedBox(height: 12),
                Text(name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...details.entries.map((entry) => _detailRow(entry.key, entry.value)),
        ],
      ),
    );
  }

  Widget _detailRow(String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFF92969E), fontSize: 11)),
          const SizedBox(height: 4),
          Text(value.isEmpty ? 'Not available' : value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}