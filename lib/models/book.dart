enum ReadingStatus { reading, finished, wish }

extension ReadingStatusLabel on ReadingStatus {
  String get label {
    switch (this) {
      case ReadingStatus.reading:
        return '읽는 중';
      case ReadingStatus.finished:
        return '다 읽음';
      case ReadingStatus.wish:
        return '읽고 싶은';
    }
  }

  static ReadingStatus fromName(String? name) {
    return ReadingStatus.values.firstWhere(
      (s) => s.name == name,
      orElse: () => ReadingStatus.reading,
    );
  }
}

const Object _keep = Object();

class Book {
  final int? id;
  final String title;
  final String author;
  final ReadingStatus status;
  final int rating; // 0~5
  final String review; // 한 줄 평
  final DateTime? startDate;
  final DateTime? endDate;
  final int totalPages;
  final int currentPage;
  final DateTime createdAt;

  const Book({
    this.id,
    required this.title,
    this.author = '',
    this.status = ReadingStatus.reading,
    this.rating = 0,
    this.review = '',
    this.startDate,
    this.endDate,
    this.totalPages = 0,
    this.currentPage = 0,
    required this.createdAt,
  });

  double get progress {
    if (totalPages <= 0) return 0;
    return (currentPage / totalPages).clamp(0.0, 1.0);
  }

  Book copyWith({
    int? id,
    String? title,
    String? author,
    ReadingStatus? status,
    int? rating,
    String? review,
    Object? startDate = _keep,
    Object? endDate = _keep,
    int? totalPages,
    int? currentPage,
    DateTime? createdAt,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      review: review ?? this.review,
      startDate: identical(startDate, _keep)
          ? this.startDate
          : startDate as DateTime?,
      endDate: identical(endDate, _keep) ? this.endDate : endDate as DateTime?,
      totalPages: totalPages ?? this.totalPages,
      currentPage: currentPage ?? this.currentPage,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'author': author,
      'status': status.name,
      'rating': rating,
      'review': review,
      'start_date': startDate?.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'total_pages': totalPages,
      'current_page': currentPage,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Book.fromMap(Map<String, Object?> m) {
    DateTime? parse(Object? v) =>
        v == null ? null : DateTime.tryParse(v.toString());
    return Book(
      id: m['id'] as int?,
      title: (m['title'] ?? '') as String,
      author: (m['author'] ?? '') as String,
      status: ReadingStatusLabel.fromName(m['status'] as String?),
      rating: (m['rating'] ?? 0) as int,
      review: (m['review'] ?? '') as String,
      startDate: parse(m['start_date']),
      endDate: parse(m['end_date']),
      totalPages: (m['total_pages'] ?? 0) as int,
      currentPage: (m['current_page'] ?? 0) as int,
      createdAt: parse(m['created_at']) ?? DateTime.now(),
    );
  }
}
