class StudentModel {
  const StudentModel({required this.id, required this.name, this.email = ''});

  final String id;
  final String name;
  final String email;

  factory StudentModel.fromJson(Map<String, dynamic> json) => StudentModel(
        id: json['_id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
      );
}