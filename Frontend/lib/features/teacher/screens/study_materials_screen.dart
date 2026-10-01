import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants/app_constants.dart';

class StudyMaterialsScreen extends StatefulWidget {
  final String token;
  final String initialClass;

  const StudyMaterialsScreen({
    super.key,
    required this.token,
    this.initialClass = '10-A',
  });

  @override
  State<StudyMaterialsScreen> createState() =>
      _StudyMaterialsScreenState();
}

class _StudyMaterialsScreenState
    extends State<StudyMaterialsScreen> {

  late String selectedClass;
  String selectedSubject = "Mathematics";
  final List<String> standards = List.generate(12, (index) => '${index + 1}');
  final List<String> sections = const ['A', 'B', 'C', 'D'];
  final TextEditingController chapterController = TextEditingController();
  List<Map<String, dynamic>> materials = [];
  bool isLoading = true;
  bool isUploading = false;

  @override
  void initState() {
    super.initState();
    selectedClass = widget.initialClass;
    loadMaterials();
  }

  Widget _buildClassSectionSelectors() {
    final classParts = selectedClass.split('-');
    final standard = classParts.first;
    final section = classParts.length > 1 ? classParts[1] : 'A';

    return Row(
      children: [
        Expanded(
          child: _buildLabeledDropdown(
            label: 'Class',
            value: standard,
            items: standards,
            onChanged: (value) {
              if (value != null) {
                setState(() => selectedClass = '$value-$section');
                loadMaterials();
              }
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildLabeledDropdown(
            label: 'Section',
            value: section,
            items: sections,
            onChanged: (value) {
              if (value != null) {
                setState(() => selectedClass = '$standard-$value');
                loadMaterials();
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildLabeledDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF8A909B))),
        const SizedBox(height: 5),
        dropdown(value, items, onChanged),
      ],
    );
  }

  @override
  void dispose() {
    chapterController.dispose();
    super.dispose();
  }

  Future<void> loadMaterials() async {
    setState(() => isLoading = true);
    try {
      final classParts = selectedClass.split('-');
      final query = [
        'className=${Uri.encodeQueryComponent(selectedClass)}',
        if (classParts.length > 1)
          'section=${Uri.encodeQueryComponent(classParts[1])}',
        'subject=${Uri.encodeQueryComponent(selectedSubject)}',
      ].join('&');
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/materials/teacher?$query'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );
      final data = jsonDecode(response.body);
      if (response.statusCode != 200 || data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to load materials');
      }
      if (!mounted) return;
      setState(() {
        materials = (data['materials'] as List? ?? [])
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      });
    } catch (error) {
      debugPrint('Load materials error: $error');
      if (mounted) _showMessage('Unable to load study materials');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> uploadMaterial() async {

    final result =
        await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        "pdf",
        "doc",
        "docx",
        "ppt",
        "pptx",
        "jpg",
        "jpeg",
        "png",
      ],
    );

    if (result.isEmpty) return;

    final file = result.first;

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text(
            "Upload Study Material",
          ),

          content: Column(
            mainAxisSize:
                MainAxisSize.min,

            children: [

              Text(
                file.name,
              ),

              const SizedBox(height: 15),

              TextField(
                controller: chapterController,
                decoration:
                    const InputDecoration(
                  labelText: "Chapter",
                ),
              ),
            ],
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await sendMaterial(file, chapterController.text.trim());
                chapterController.clear();
              },
              child: const Text("Upload"),
            ),
          ],
        );
      },
    );
  }

  Future<void> sendMaterial(
    PlatformFile file,
    String chapter,
  ) async {
    setState(() => isUploading = true);
    try {
      final request =
          http.MultipartRequest(
        "POST",
        Uri.parse(
          "${AppConstants.baseUrl}/materials",
        ),
      );

      request.headers["Authorization"] =
          "Bearer ${widget.token}";

      request.fields["className"] =
          selectedClass;

        final classParts = selectedClass.split('-');
        request.fields["section"] =
          classParts.length > 1 ? classParts[1] : 'A';

      request.fields["subject"] =
          selectedSubject;

      request.fields["title"] =
          file.name;

        request.fields["chapter"] = chapter;

      if (file.path != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            "file",
            file.path!,
          ),
        );
      } else {
        throw Exception('Selected file has no local path');
      }

      final response =
          await request.send();

      final responseBody = await response.stream.bytesToString();
      final data = jsonDecode(responseBody);
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          data['success'] == true) {
        if (mounted) _showMessage('Study material uploaded');
        await loadMaterials();
      } else {
        if (mounted) {
          _showMessage(data['message']?.toString() ?? 'Upload failed');
        }
      }
    } catch (e) {
      debugPrint("MATERIAL UPLOAD ERROR: $e");
      if (mounted) _showMessage('Unable to upload study material');
    } finally {
      if (mounted) setState(() => isUploading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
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
          "Study Materials",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: loadMaterials,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                children: [
                  _buildClassSectionSelectors(),
                  const SizedBox(height: 14),
                  _buildLabeledDropdown(
                    label: 'Subject',
                    value: selectedSubject,
                    items: const [
                      'Mathematics',
                      'English',
                      'Science',
                      'Physics',
                      'Chemistry',
                      'Biology',
                      'Computer Science',
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => selectedSubject = value);
                      loadMaterials();
                    },
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: isUploading ? null : uploadMaterial,
                      icon: isUploading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.upload_file_outlined),
                      label: Text(isUploading ? 'Uploading...' : 'Upload Material'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF3367D6),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Uploaded Materials',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (materials.isEmpty)
                    _emptyMaterials()
                  else
                    ...materials.map(_materialCard),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyMaterials() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: const Column(
        children: [
          Icon(Icons.folder_open_outlined, size: 34, color: Color(0xFF8A909B)),
          SizedBox(height: 9),
          Text('No materials uploaded for this class and subject.'),
        ],
      ),
    );
  }

  Widget _materialCard(Map<String, dynamic> material) {
    final title = material['title']?.toString() ?? 'Study material';
    final fileName = material['fileName']?.toString() ?? title;
    final chapter = material['chapter']?.toString() ?? '';
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          const Icon(Icons.insert_drive_file_outlined,
              color: Color(0xFF3367D6), size: 25),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text(
                  [fileName, if (chapter.isNotEmpty) chapter].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF777D86)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget dropdown(
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Container(
      height: 50,

      padding:
          const EdgeInsets.symmetric(
        horizontal: 10,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(10),

        border: Border.all(
          color: Colors.grey.shade300,
        ),
      ),

      child:
          DropdownButtonHideUnderline(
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
}