class PaginationMeta {
  final int totalComment;
  final int page;
  final int limit;
  final int totalPages;

  PaginationMeta({
    required this.totalComment,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      totalComment: json['totalComment'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 5,
      totalPages: json['totalPages'] ?? 1,
    );
  }
}
