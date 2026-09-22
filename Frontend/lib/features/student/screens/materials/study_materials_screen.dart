import 'package:flutter/material.dart';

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

              indicator:
                  BoxDecoration(
                color:
                    const Color(0xFF3367D6),

                borderRadius:
                    BorderRadius.circular(10),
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
                const Center(
                  child: Text("Shared Materials"),
                ),
                const Center(
                  child: Text("Favorites"),
                ),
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