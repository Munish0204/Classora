class ApiResponse<T> {
  const ApiResponse({required this.success, this.data, this.message});

  final bool success;
  final T? data;
  final String? message;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic value)? parser,
  ) {
    final value = json['data'] ?? json['user'];
    return ApiResponse(
      success: json['success'] == true,
      data: parser == null || value == null ? null : parser(value),
      message: json['message']?.toString(),
    );
  }
}