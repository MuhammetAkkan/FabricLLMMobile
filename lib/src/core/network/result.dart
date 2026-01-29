class Result<T> {
  final bool isSuccess;
  final T? value;
  final String? message;
  final String? error;

  Result({required this.isSuccess, this.value, this.message, this.error});

  factory Result.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return Result(
      isSuccess: json['isSuccess'] ?? false,
      value: json['value'] != null && fromJsonT != null
          ? fromJsonT(json['value'])
          : null,
      message: json['message'],
      error: json['error'],
    );
  }
}

class PagedResult<T> {
  final List<T> items;
  final int totalCount;
  final int pageNumber;
  final int pageSize;
  final int totalPages;
  final bool hasPreviousPage;
  final bool hasNextPage;

  PagedResult({
    required this.items,
    required this.totalCount,
    required this.pageNumber,
    required this.pageSize,
    required this.totalPages,
    required this.hasPreviousPage,
    required this.hasNextPage,
  });

  factory PagedResult.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic) fromJsonT,
  ) {
    var itemsJson = json['items'] as List;
    List<T> items = itemsJson.map((i) => fromJsonT(i)).toList();

    return PagedResult(
      items: items,
      totalCount: json['totalCount'] ?? 0,
      pageNumber: json['pageNumber'] ?? 1,
      pageSize: json['pageSize'] ?? 10,
      totalPages: json['totalPages'] ?? 0,
      hasPreviousPage: json['hasPreviousPage'] ?? false,
      hasNextPage: json['hasNextPage'] ?? false,
    );
  }
}
