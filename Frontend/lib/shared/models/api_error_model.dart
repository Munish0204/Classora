class ApiErrorModel {
  const ApiErrorModel({required this.message, this.statusCode});

  final String message;
  final int? statusCode;

  factory ApiErrorModel.fromJson(Map<String, dynamic> json) => ApiErrorModel(
        message: json['message']?.toString() ?? 'Something went wrong',
        statusCode: json['statusCode'] as int?,
      );
}