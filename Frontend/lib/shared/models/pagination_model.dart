class PaginationModel {
  const PaginationModel({this.page = 1, this.limit = 20, this.total = 0});

  final int page;
  final int limit;
  final int total;

  factory PaginationModel.fromJson(Map<String, dynamic> json) => PaginationModel(
        page: json['page'] as int? ?? 1,
        limit: json['limit'] as int? ?? 20,
        total: json['total'] as int? ?? 0,
      );
}