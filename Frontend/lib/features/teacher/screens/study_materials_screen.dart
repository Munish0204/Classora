import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants/app_constants.dart';

class StudyMaterialsScreen extends StatefulWidget {
  final String token;

  const StudyMaterialsScreen({
    super.key,
    required this.token,
  });

  @override
  State<StudyMaterialsScreen> createState() =>
      _StudyMaterialsScreenState();
}

class _StudyMaterialsScreenState
    extends State<StudyMaterialsScreen>
    with SingleTickerProviderStateMixin {

  late TabController tabController;

  String selectedClass = "10-A";
  String selectedSubject = "Mathematics";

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
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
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

                await sendMaterial(file);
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
  ) async {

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

      request.fields["subject"] =
          selectedSubject;

      request.fields["title"] =
          file.name;

      if (file.path != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            "file",
            file.path!,
          ),
        );
      }

      final response =
          await request.send();

      if (response.statusCode == 200 ||
          response.statusCode == 201) {

        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(
            const SnackBar(
              content: Text(
                "Study material uploaded",
              ),
            ),
          );
        }

      } else {

        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(
            const SnackBar(
              content: Text(
                "Upload failed",
              ),
            ),
          );
        }
      }

    } catch (e) {

      debugPrint(
        "MATERIAL UPLOAD ERROR: $e",
      );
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
          "Study Materials",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Column(
        children: [

          Container(
            margin:
                const EdgeInsets.symmetric(
              horizontal: 18,
            ),

            height: 48,

            decoration: BoxDecoration(
              color:
                  const Color(0xFFE9ECF3),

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

              dividerColor:
                  Colors.transparent,

              tabs: const [
                Tab(text: "My Materials"),
                Tab(text: "Shared"),
                Tab(text: "Favorites"),
              ],
            ),
          ),

          const SizedBox(height: 15),

          Expanded(
            child: TabBarView(
              controller: tabController,

              children: [
                buildMaterials(),
                buildShared(),
                buildFavorites(),
              ],
            ),
          ),
        ],
      ),

      floatingActionButton:
          FloatingActionButton.extended(
        backgroundColor:
            const Color(0xFF3367D6),

        onPressed: uploadMaterial,

        icon: const Icon(
          Icons.add,
          color: Colors.white,
        ),

        label: const Text(
          "Upload",
          style: TextStyle(
            color: Colors.white,
          ),
        ),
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

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget chapterCard(
    Map<String, dynamic> chapter,
  ) {

    return Container(
      margin:
          const EdgeInsets.only(bottom: 10),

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
    );
  }

  Widget buildShared() {

    return const Center(
      child: Text(
        "Shared Materials",
      ),
    );
  }

  Widget buildFavorites() {

    return const Center(
      child: Text(
        "Favorite Materials",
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