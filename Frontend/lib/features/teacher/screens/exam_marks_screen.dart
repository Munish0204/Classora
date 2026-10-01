import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

import '../../../core/services/api_service.dart';
import '../providers/mark_provider.dart';

class ExamMarksScreen extends StatefulWidget {
  const ExamMarksScreen({super.key, this.initialClass = '10-A'});

  final String initialClass;

  @override
  State<ExamMarksScreen> createState() => _ExamMarksScreenState();
}

class _ExamMarksScreenState extends State<ExamMarksScreen> {
  int selectedTab = 0;

  late String selectedClass;
  String selectedSubject = 'Mathematics';
  String selectedExam = 'Unit Test 1';
  String selectedExamType = 'Unit Test';

  List<Map<String, dynamic>> students = [];
  List<Map<String, dynamic>> savedExamMarks = [];
  bool isLoadingStudents = false;
  bool isLoadingSavedMarks = false;
  bool isSavingMarks = false;
  bool isLoadingResults = false;
  String? resultsError;
  int resultsRequestId = 0;
  int savedMarksRequestId = 0;
  final Map<String, TextEditingController> markControllers = {};

  DateTime selectedDate = DateTime.now();

  final TextEditingController examNameController =
      TextEditingController(text: 'Unit Test 1');

  final TextEditingController totalMarksController =
      TextEditingController(text: '50');

  String? questionPaperName;
  String? answerKeyName;

  final List<String> standards = List.generate(12, (index) => '${index + 1}');
  final List<String> sections = const ['A', 'B', 'C', 'D'];

  final List<String> subjects = [
    'Mathematics',
    'Physics',
    'Chemistry',
    'Computer Science',
    'English',
    'Tamil',
    'Biology',
  ];

  final List<String> examTypes = [
    'Unit Test',
    'Monthly Test',
    'Quarterly',
    'Half Yearly',
    'Annual Exam',
    'Model Exam',
  ];

  @override
  void initState() {
    super.initState();
    selectedClass = widget.initialClass;
    loadStudentsByClass();
  }

  Widget _buildClassSectionSelectors({
    bool reloadStudents = false,
    bool reloadResults = false,
  }) {
    final classParts = selectedClass.split('-');
    final standard = classParts.first;
    final section = classParts.length > 1 ? classParts[1] : 'A';

    return Row(
      children: [
        Expanded(
          child: _buildDropdown(
            label: 'Class',
            value: standard,
            items: standards,
            onChanged: (value) {
              if (value != null) {
                _updateSelectedClass(
                  value,
                  section,
                  reloadStudents,
                  reloadResults,
                );
              }
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildDropdown(
            label: 'Section',
            value: section,
            items: sections,
            onChanged: (value) {
              if (value != null) {
                _updateSelectedClass(
                  standard,
                  value,
                  reloadStudents,
                  reloadResults,
                );
              }
            },
          ),
        ),
      ],
    );
  }

  void _updateSelectedClass(
    String standard,
    String section,
    bool reloadStudents,
    bool reloadResults,
  ) {
    setState(() => selectedClass = '$standard-$section');
    if (reloadStudents) {
      savedMarksRequestId++;
      loadStudentsByClass();
    }
    if (reloadResults) _loadExamResults();
  }

  Future<void> _loadExamResults() async {
    final requestId = ++resultsRequestId;
    setState(() {
      isLoadingResults = true;
      resultsError = null;
    });

    try {
      final query = [
        'className=${Uri.encodeQueryComponent(selectedClass)}',
        'subject=${Uri.encodeQueryComponent(selectedSubject)}',
        'examName=${Uri.encodeQueryComponent(selectedExam)}',
      ].join('&');
      final response = await ApiService.get('/exam-marks?$query');
      final resultList = response['marks'];
      if (response['success'] != true || resultList is! List) {
        throw Exception(response['message'] ?? 'Failed to load exam results');
      }

      if (!mounted || requestId != resultsRequestId) return;
      setState(() {
        savedExamMarks = resultList
            .whereType<Map>()
            .map((mark) => Map<String, dynamic>.from(mark))
            .toList();
      });
    } catch (error) {
      if (!mounted || requestId != resultsRequestId) return;
      setState(() => resultsError = error.toString());
    } finally {
      if (mounted && requestId == resultsRequestId) {
        setState(() => isLoadingResults = false);
      }
    }
  }

  Future<void> _loadExistingMarks() async {
    final requestId = ++savedMarksRequestId;
    final className = selectedClass;
    final subject = selectedSubject;
    final examName = selectedExam;
    setState(() => isLoadingSavedMarks = true);

    try {
      final query = [
        'className=${Uri.encodeQueryComponent(className)}',
        'subject=${Uri.encodeQueryComponent(subject)}',
        'examName=${Uri.encodeQueryComponent(examName)}',
      ].join('&');
      final response = await ApiService.get('/exam-marks?$query');
      final resultList = response['marks'];
      if (response['success'] != true || resultList is! List) {
        throw Exception(response['message'] ?? 'Failed to load saved marks');
      }

      if (!mounted || requestId != savedMarksRequestId) return;
      final records = resultList.whereType<Map>().toList();
      for (final record in records) {
        final rollNo = record['rollNumber']?.toString() ?? '';
        if (rollNo.isEmpty) continue;
        final key = '$className|$subject|$examName|$rollNo';
        final controller = markControllers.putIfAbsent(
          key,
          () => TextEditingController(),
        );
        controller.text = (record['marksObtained'] ?? '').toString();
      }

      if (records.isNotEmpty && records.first['maxMarks'] != null) {
        totalMarksController.text = records.first['maxMarks'].toString();
      }
      setState(() {});
    } catch (error) {
      if (mounted && requestId == savedMarksRequestId) {
        showMessage('Unable to load saved marks');
        debugPrint('Saved marks loading error: $error');
      }
    } finally {
      if (mounted && requestId == savedMarksRequestId) {
        setState(() => isLoadingSavedMarks = false);
      }
    }
  }

  @override
  void dispose() {
    examNameController.dispose();
    totalMarksController.dispose();
    for (final controller in markControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> loadStudentsByClass() async {
    setState(() {
      isLoadingStudents = true;
      students = [];
    });

    try {
      final classParts = selectedClass.split('-');
      if (classParts.length != 2) {
        throw const FormatException('Invalid class selection');
      }

      final standard = Uri.encodeQueryComponent(classParts[0].trim());
      final section = Uri.encodeQueryComponent(classParts[1].trim());
      final data = await ApiService.get(
        '/students/class?standard=$standard&section=$section',
      );

      final studentList = data['students'];
      if (data['success'] != true || studentList is! List) {
        throw Exception(data['message'] ?? 'Failed to load students');
      }

      final loadedStudents = studentList
          .whereType<Map>()
          .map<Map<String, dynamic>>((student) => {
                'id': student['_id']?.toString() ?? '',
                'name': student['name']?.toString() ?? '',
                'rollNo': student['rollNumber']?.toString() ?? '',
                'className': student['className']?.toString() ?? '',
              })
          .toList();

      if (!mounted) return;
      setState(() {
        students = loadedStudents;
      });
      await _loadExistingMarks();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        students = [];
      });
      showMessage('Unable to load students');
      debugPrint('Student loading error: $error');
    } finally {
      if (mounted) {
        setState(() {
          isLoadingStudents = false;
        });
      }
    }
  }

  String _markKey(String rollNo) =>
      '$selectedClass|$selectedSubject|$selectedExam|$rollNo';

  TextEditingController _controllerForStudent(String rollNo) {
    final key = _markKey(rollNo);
    return markControllers.putIfAbsent(key, () {
      final savedMark = context.read<MarkProvider>().markFor(
            className: selectedClass,
            subject: selectedSubject,
            examName: selectedExam,
            rollNumber: rollNo,
          );
      return TextEditingController(text: savedMark?.mark.toString() ?? '');
    });
  }

  Future<void> saveMarks() async {
    final maxMarks = int.tryParse(totalMarksController.text.trim());
    if (maxMarks == null || maxMarks <= 0) {
      showMessage('Enter a valid total mark');
      return;
    }

    final enteredMarks = <StudentMark>[];
    for (final student in students) {
      final rollNo = student['rollNo'].toString();
      final value = _controllerForStudent(rollNo).text.trim();
      if (value.isEmpty) continue;

      final mark = int.tryParse(value);
      if (mark == null || mark < 0 || mark > maxMarks) {
        showMessage(
          'Enter a mark from 0 to $maxMarks for ${student['name']}',
        );
        return;
      }

      enteredMarks.add(StudentMark(
        className: selectedClass,
        subject: selectedSubject,
        examName: selectedExam,
        studentName: student['name'].toString(),
        rollNumber: rollNo,
        mark: mark,
        maxMarks: maxMarks,
      ));
    }

    setState(() => isSavingMarks = true);
    try {
      final response = await ApiService.post('/exam-marks', {
        'className': selectedClass,
        'subject': selectedSubject,
        'examName': selectedExam,
        'maxMarks': maxMarks,
        'marks': enteredMarks.map((mark) {
          final student = students.firstWhere(
            (student) => student['rollNo'].toString() == mark.rollNumber,
          );
          return {
            'studentId': student['id'],
            'marksObtained': mark.mark,
          };
        }).toList(),
      });

      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Failed to save marks');
      }

      if (!mounted) return;
      context.read<MarkProvider>().saveExamMarks(
            className: selectedClass,
            subject: selectedSubject,
            examName: selectedExam,
            marks: enteredMarks,
          );
      showMessage(enteredMarks.isEmpty
          ? 'Marks cleared for this exam'
          : 'Marks saved successfully');
    } catch (error) {
      if (mounted) showMessage('Unable to save marks: $error');
    } finally {
      if (mounted) setState(() => isSavingMarks = false);
    }
  }

  Future<void> selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> pickQuestionPaper() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );

    if (result.isEmpty) {
      return;
    }

    setState(() {
      questionPaperName = result.first.name;
    });
  }

  Future<void> pickAnswerKey() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );

    if (result.isEmpty) {
      return;
    }

    setState(() {
      answerKeyName = result.first.name;
    });
  }

  String formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];

    const weekdays = [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun'
    ];

    return '${weekdays[date.weekday - 1]}, '
        '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} ${date.year}';
  }

  void createExam() {
    if (examNameController.text.trim().isEmpty) {
      showMessage('Please enter exam name');
      return;
    }

    if (totalMarksController.text.trim().isEmpty) {
      showMessage('Please enter total marks');
      return;
    }

    // Later connect this to your Express + MongoDB API.
    print({
      'className': selectedClass,
      'subject': selectedSubject,
      'examName': examNameController.text,
      'examType': selectedExamType,
      'totalMarks': totalMarksController.text,
      'examDate': selectedDate.toIso8601String(),
      'questionPaper': questionPaperName,
      'answerKey': answerKeyName,
    });

    showMessage('Exam created successfully');

    setState(() {
      selectedTab = 1;
    });
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black87,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Exams / Marks',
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
            const SizedBox(height: 8),

            // TOP TABS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _buildTab(
                    title: 'Create Exam',
                    index: 0,
                  ),
                  const SizedBox(width: 6),
                  _buildTab(
                    title: 'Enter Marks',
                    index: 1,
                  ),
                  const SizedBox(width: 6),
                  _buildTab(
                    title: 'View Results',
                    index: 2,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
                child: _buildSelectedPage(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab({
    required String title,
    required int index,
  }) {
    final bool active = selectedTab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedTab = index;
          });
          if (index == 2) _loadExamResults();
        },
        child: Container(
          height: 42,
          decoration: BoxDecoration(
            color: active
                ? const Color(0xFF246BFE)
                : const Color(0xFFF0F2F7),
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              color: active ? Colors.white : const Color(0xFF777B85),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedPage() {
    switch (selectedTab) {
      case 1:
        return _buildEnterMarksPage();

      case 2:
        return _buildResultsPage();

      default:
        return _buildCreateExamPage();
    }
  }

  // ============================================================
  // CREATE EXAM
  // ============================================================

  Widget _buildCreateExamPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),

        // CLASS + SUBJECT
        _buildClassSectionSelectors(),

        const SizedBox(height: 14),

        _buildDropdown(
          label: 'Subject',
          value: selectedSubject,
          items: subjects,
          onChanged: (value) {
            if (value != null) {
              setState(() => selectedSubject = value);
              _loadExistingMarks();
            }
          },
        ),

        const SizedBox(height: 14),

        _buildLabel('Exam Name'),

        const SizedBox(height: 6),

        _buildTextField(
          controller: examNameController,
          hint: 'Enter exam name',
        ),

        const SizedBox(height: 14),

        // EXAM TYPE + TOTAL MARKS
        Row(
          children: [
            Expanded(
              child: _buildDropdown(
                label: 'Exam Type',
                value: selectedExamType,
                items: examTypes,
                onChanged: (value) {
                  setState(() {
                    selectedExamType = value!;
                  });
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('Total Marks'),
                  const SizedBox(height: 6),
                  _buildTextField(
                    controller: totalMarksController,
                    keyboardType: TextInputType.number,
                    hint: '50',
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        _buildLabel('Exam Date'),

        const SizedBox(height: 6),

        GestureDetector(
          onTap: selectDate,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFFE0E2E8),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    formatDate(selectedDate),
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF444750),
                    ),
                  ),
                ),
                const Icon(
                  Icons.calendar_month_outlined,
                  size: 20,
                  color: Color(0xFF747982),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        // QUESTION PAPER
        _buildLabel('Upload Question Paper (Optional)'),

        const SizedBox(height: 6),

        _buildFileUpload(
          fileName: questionPaperName,
          onTap: pickQuestionPaper,
        ),

        const SizedBox(height: 14),

        // ANSWER KEY
        _buildLabel('Upload Answer Key (Optional)'),

        const SizedBox(height: 6),

        _buildFileUpload(
          fileName: answerKeyName,
          onTap: pickAnswerKey,
        ),

        const SizedBox(height: 22),

        // CREATE BUTTON
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: createExam,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF246BFE),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            child: const Text(
              'Create Exam',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // ENTER MARKS
  // ============================================================

  Widget _buildEnterMarksPage() {
    final addedStudents = students.where((student) {
      return _controllerForStudent(student['rollNo']!).text.trim().isNotEmpty;
    }).toList();
    final availableStudents = students.where((student) {
      return _controllerForStudent(student['rollNo']!).text.trim().isEmpty;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),

        _buildClassSectionSelectors(reloadStudents: true),

        const SizedBox(height: 14),

        _buildDropdown(
          label: 'Subject',
          value: selectedSubject,
          items: subjects,
          onChanged: (value) {
            if (value != null) setState(() => selectedSubject = value);
          },
        ),

        const SizedBox(height: 16),

        _buildLabel('Select Exam'),

        const SizedBox(height: 6),

        _buildDropdown(
          label: '',
          value: selectedExam,
          items: const [
            'Unit Test 1',
            'Unit Test 2',
            'Quarterly Exam',
            'Half Yearly Exam',
            'Annual Exam',
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() => selectedExam = value);
              _loadExistingMarks();
            }
          },
        ),

        const SizedBox(height: 14),

        _buildLabel('Total Marks'),

        const SizedBox(height: 6),

        _buildTextField(
          controller: totalMarksController,
          keyboardType: TextInputType.number,
          hint: 'Enter total marks',
        ),

        const SizedBox(height: 20),

        _buildLabel('Select Student'),

        const SizedBox(height: 6),

        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE0E2E8)),
          ),
          child: isLoadingStudents || isLoadingSavedMarks
              ? const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF246BFE),
                    ),
                  ),
                )
              : DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    hint: Text(
                      students.isEmpty ? 'No students found' : 'Select Student',
                      style: const TextStyle(
                        color: Color(0xFF8A8D95),
                        fontSize: 13,
                      ),
                    ),
                    icon: const Icon(
                      Icons.keyboard_arrow_down,
                      color: Color(0xFF747982),
                    ),
                    items: availableStudents.map((student) {
                      final rollNo = student['rollNo'].toString();
                      return DropdownMenuItem<String>(
                        value: rollNo,
                        child: Text(
                          '$rollNo - ${student['name']}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF444750),
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: availableStudents.isEmpty
                        ? null
                        : (rollNo) {
                            if (rollNo != null) _showEnterMarkDialog(rollNo);
                          },
                  ),
                ),
        ),

        const SizedBox(height: 22),

        const Text(
          'Student Marks',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 10),

        if (addedStudents.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE4E6EB)),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.person_add_alt_1_outlined,
                  size: 30,
                  color: Color(0xFF9AA0AA),
                ),
                SizedBox(height: 8),
                Text(
                  'No students added yet',
                  style: TextStyle(color: Color(0xFF777B85), fontSize: 13),
                ),
                SizedBox(height: 4),
                Text(
                  'Select a student above to enter marks',
                  style: TextStyle(color: Color(0xFF9AA0AA), fontSize: 11),
                ),
              ],
            ),
          )
        else
          ...addedStudents.map((student) {
            final rollNo = student['rollNo'].toString();
            return _buildAddedStudentMark(
              rollNo: rollNo,
              name: student['name'].toString(),
              controller: _controllerForStudent(rollNo),
            );
          }),

        const SizedBox(height: 18),

        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: addedStudents.isEmpty ||
                isSavingMarks ||
                isLoadingSavedMarks
              ? null
              : saveMarks,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF246BFE),
              disabledBackgroundColor: const Color(0xFFBFC9DC),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            child: Text(
              isSavingMarks ? 'Saving...' : 'Save Marks',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showEnterMarkDialog(String rollNo) {
    final student = students.firstWhere(
      (student) => student['rollNo'].toString() == rollNo,
    );
    final controller = _controllerForStudent(rollNo);
    final isEditingMark = controller.text.trim().isNotEmpty;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: Text(
            student['name'].toString(),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Roll No: ${student['rollNo']}',
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 16),
              Text(
                isEditingMark ? 'Edit Marks' : 'Enter Marks',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  hintText: 'Enter marks',
                  suffixText: '/ ${totalMarksController.text}',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                final mark = int.tryParse(controller.text.trim());
                final maxMarks = int.tryParse(totalMarksController.text.trim());

                if (mark == null) {
                  showMessage('Please enter valid marks');
                  return;
                }
                if (maxMarks == null || maxMarks <= 0) {
                  showMessage('Invalid total marks');
                  return;
                }
                if (mark < 0 || mark > maxMarks) {
                  showMessage('Enter marks between 0 and $maxMarks');
                  return;
                }

                context.read<MarkProvider>().upsertStudentMark(StudentMark(
                      className: selectedClass,
                      subject: selectedSubject,
                      examName: selectedExam,
                      studentName: student['name'].toString(),
                      rollNumber: rollNo,
                      mark: mark,
                      maxMarks: maxMarks,
                    ));
                Navigator.pop(dialogContext);
                setState(() {});
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF246BFE),
                foregroundColor: Colors.white,
              ),
              child: Text(isEditingMark ? 'Update Mark' : 'Add Mark'),
            ),
          ],
        );
      },
    );
  }

  void _removeStudentMark(String rollNo, TextEditingController controller) {
    context.read<MarkProvider>().removeStudentMark(
          className: selectedClass,
          subject: selectedSubject,
          examName: selectedExam,
          rollNumber: rollNo,
        );
    controller.clear();
    setState(() {});
    showMessage('Student mark removed');
  }

  Widget _buildAddedStudentMark({
    required String rollNo,
    required String name,
    required TextEditingController controller,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFE4E6EB),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0xFFEAF0FF),
            child: Text(
              rollNo,
              style: const TextStyle(
                color: Color(0xFF246BFE),
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF25272D),
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5FF),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              '${controller.text}/${totalMarksController.text}',
              style: const TextStyle(
                color: Color(0xFF246BFE),
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),

          const SizedBox(width: 6),

          IconButton(
            tooltip: 'Edit mark',
            icon: const Icon(
              Icons.edit_outlined,
              size: 19,
              color: Color(0xFF777B85),
            ),
            onPressed: () => _showEnterMarkDialog(rollNo),
          ),
          IconButton(
            tooltip: 'Delete mark',
            icon: const Icon(
              Icons.delete_outline,
              size: 19,
              color: Color(0xFFD64545),
            ),
            onPressed: () => _removeStudentMark(rollNo, controller),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // VIEW RESULTS
  // ============================================================

  Widget _buildResultsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),

        _buildClassSectionSelectors(reloadResults: true),

        const SizedBox(height: 14),

        _buildDropdown(
          label: 'Subject',
          value: selectedSubject,
          items: subjects,
          onChanged: (value) {
            if (value != null) {
              setState(() => selectedSubject = value);
              _loadExamResults();
            }
          },
        ),

        const SizedBox(height: 16),

        _buildDropdown(
          label: 'Exam',
          value: selectedExam,
          items: const [
            'Unit Test 1',
            'Unit Test 2',
            'Quarterly Exam',
            'Half Yearly Exam',
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() => selectedExam = value);
              _loadExamResults();
            }
          },
        ),

        const SizedBox(height: 18),

        const Text(
          'Results',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 10),

        if (isLoadingResults)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (resultsError != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Center(
              child: Column(
                children: [
                  const Text('Unable to load saved results.'),
                  TextButton(
                    onPressed: _loadExamResults,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          )
        else if (savedExamMarks.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Center(
              child: Text(
                'No marks entered for this exam yet.',
                style: TextStyle(color: Color(0xFF777B85), fontSize: 13),
              ),
            ),
          )
        else
          ...savedExamMarks.map((record) {
            final mark = (record['marksObtained'] as num?)?.toInt() ?? 0;
            final maxMarks = (record['maxMarks'] as num?)?.toInt() ?? 0;
            final percentage = maxMarks == 0 ? 0 : mark * 100 ~/ maxMarks;
            return _buildResultCard(
              name: record['studentName']?.toString() ?? '',
              rollNo: record['rollNumber']?.toString() ?? '',
              subject: record['subject']?.toString() ?? selectedSubject,
              mark: '$mark / $maxMarks',
              percentage: '$percentage%',
            );
          }),
      ],
    );
  }

  Widget _buildResultCard({
    required String name,
    required String rollNo,
    required String subject,
    required String mark,
    required String percentage,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFE4E6EB),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0xFFEAF0FF),
            child: Text(
              rollNo,
              style: const TextStyle(
                color: Color(0xFF246BFE),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  mark,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subject,
                  style: const TextStyle(
                    color: Color(0xFF777B85),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          Text(
            percentage,
            style: const TextStyle(
              color: Color(0xFF246BFE),
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // COMMON WIDGETS
  // ============================================================

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Color(0xFF454851),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(
        fontSize: 13,
        color: Color(0xFF33363D),
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: Color(0xFF9A9DA5),
          fontSize: 13,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Color(0xFFE0E2E8),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Color(0xFFE0E2E8),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Color(0xFF246BFE),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          _buildLabel(label),
          const SizedBox(height: 6),
        ],
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFFE0E2E8),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(
                Icons.keyboard_arrow_down,
                size: 20,
                color: Color(0xFF747982),
              ),
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF444750),
              ),
              items: items.map((item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFileUpload({
    required String? fileName,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: const Color(0xFFE0E2E8),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.add,
              color: Color(0xFF246BFE),
              size: 22,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                fileName ?? 'Add File',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fileName != null
                      ? const Color(0xFF33363D)
                      : const Color(0xFF246BFE),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}