import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../core/constants/app_constants.dart';

class StudentStudyMaterialsScreen
    extends StatefulWidget {

  final String token;

  const StudentStudyMaterialsScreen({
    super.key,
    required this.token,
  });

  @override
  State<StudentStudyMaterialsScreen> createState() =>
      _StudentStudyMaterialsScreenState();
}

class _StudentStudyMaterialsScreenState
    extends State<StudentStudyMaterialsScreen>
    with SingleTickerProviderStateMixin {

  late TabController tabController;

  String selectedClass = "10-A";
  String selectedSubject = "Mathematics";
  String studentClass = '';
  List<Map<String, dynamic>> materials = [];
  bool isLoading = true;
  String? loadError;

  final chapters = [
    {
      "chapter": "Chapter 1",
      "title": "Real Numbers",
      "files": 5,
    },
    {
      "chapter": "Chapter 2",
      "title": "Polynomials",
      "files": 8,
    },
    {
      "chapter": "Chapter 3",
      "title": "Pair of Linear Equations",
      "files": 6,
    },
    {
      "chapter": "Chapter 4",
      "title": "Quadratic Equations",
      "files": 7,
    },
    {
      "chapter": "Chapter 5",
      "title": "Arithmetic Progressions",
      "files": 4,
    },
  ];

  @override
  void initState() {
    super.initState();

    tabController = TabController(
      length: 3,
      vsync: this,
    );
    _loadMaterials();
  }

  Future<void> _loadMaterials() async {
    setState(() {
      isLoading = true;
      loadError = null;
    });
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/materials/student'),
        headers: {'Authorization': 'Bearer ${widget.token}'},
      );
      final data = jsonDecode(response.body);
      if (response.statusCode != 200 || data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to load materials');
      }
      final records = data['materials'];
      if (!mounted) return;
      setState(() {
        studentClass = data['className']?.toString() ?? '';
        materials = records is List
            ? records.whereType<Map>()
                .map((record) => Map<String, dynamic>.from(record))
                .toList()
            : [];
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => loadError = error.toString());
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text('Study Materials'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadMaterials,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          children: [
            Text(
              studentClass.isEmpty ? 'Materials for your class' : 'Class $studentClass',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (loadError != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Text('Unable to load study materials.'),
                      TextButton(onPressed: _loadMaterials, child: const Text('Retry')),
                    ],
                  ),
                ),
              )
            else if (materials.isEmpty)
              _emptyMaterials()
            else
              ...materials.map(_materialCard),
          ],
        ),
      ),
    );
  }

  Widget _emptyMaterials() => Container(
        padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: const Column(
          children: [
            Icon(Icons.folder_open_outlined, size: 36, color: Color(0xFF8A909B)),
            SizedBox(height: 10),
            Text('No study materials have been uploaded for your class yet.',
                textAlign: TextAlign.center),
          ],
        ),
      );

  Widget _materialCard(Map<String, dynamic> material) {
    final title = material['title']?.toString() ?? 'Study material';
    final chapter = material['chapter']?.toString() ?? '';
    final subject = material['subjectName']?.toString() ?? '';
    final fileName = material['fileName']?.toString() ?? title;
    final createdAt = DateTime.tryParse(material['createdAt']?.toString() ?? '');
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF0FF),
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(Icons.insert_drive_file_outlined,
                color: Color(0xFF5663A4)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  [subject, if (chapter.isNotEmpty) chapter, fileName]
                      .where((value) => value.isNotEmpty)
                      .join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: Color(0xFF777D86)),
                ),
                if (createdAt != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    '${createdAt.day}/${createdAt.month}/${createdAt.year}',
                    style: const TextStyle(fontSize: 10, color: Color(0xFF92969E)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMaterials() {

    return SingleChildScrollView(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 18,
      ),

      child: Column(
        children: [

          Row(
            children: [

              Expanded(
                child: dropdown(
                  selectedClass,
                  const [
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
                  (value) {
                    setState(() {
                      selectedClass =
                          value!;
                    });
                  },
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: dropdown(
                  selectedSubject,
                  const [
                    "Mathematics",
                    "English",
                    "Science",
                    "Physics",
                    "Chemistry",
                    "Biology",
                    "Computer Science",
                  ],
                  (value) {
                    setState(() {
                      selectedSubject =
                          value!;
                    });
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          ...chapters.map(
            (chapter) =>
                chapterCard(chapter),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget chapterCard(
    Map<String, dynamic> chapter,
  ) {

    return GestureDetector(
      onTap: () {

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                ChapterFilesScreen(
              chapter:
                  chapter["title"],
            ),
          ),
        );
      },

      child: Container(
        margin:
            const EdgeInsets.only(
          bottom: 10,
        ),

        padding:
            const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: Colors.white,

          borderRadius:
              BorderRadius.circular(12),
        ),

        child: Row(
          children: [

            Container(
              width: 48,
              height: 48,

              decoration: BoxDecoration(
                color:
                    const Color(0xFFFFF2DA),

                borderRadius:
                    BorderRadius.circular(10),
              ),

              child: const Icon(
                Icons.folder,
                color:
                    Color(0xFFE5A72F),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  Text(
                    chapter["chapter"],
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    chapter["title"],
                    style: const TextStyle(
                      fontWeight:
                          FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    "${chapter["files"]} files",
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.chevron_right,
            ),
          ],
        ),
      ),
    );
  }

  Widget dropdown(
    String value,
    List<String> items,
    Function(String?) onChanged,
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

class ChapterFilesScreen extends StatelessWidget {

  final String chapter;

  const ChapterFilesScreen({
    super.key,
    required this.chapter,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text(chapter),
      ),

      body: ListView(
        padding: const EdgeInsets.all(18),

        children: const [

          ListTile(
            leading:
                Icon(Icons.picture_as_pdf),
            title: Text(
              "Chapter Notes.pdf",
            ),
            subtitle: Text(
              "PDF • 2.4 MB",
            ),
            trailing:
                Icon(Icons.download),
          ),

          ListTile(
            leading:
                Icon(Icons.picture_as_pdf),
            title: Text(
              "Important Questions.pdf",
            ),
            subtitle: Text(
              "PDF • 1.8 MB",
            ),
            trailing:
                Icon(Icons.download),
          ),

          ListTile(
            leading:
                Icon(Icons.image),
            title: Text(
              "Formula Sheet.jpg",
            ),
            subtitle: Text(
              "Image",
            ),
            trailing:
                Icon(Icons.download),
          ),
        ],
      ),
    );
  }
}