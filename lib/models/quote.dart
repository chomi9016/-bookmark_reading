class Quote {
  final int? id;
  final int bookId;
  final String content;
  final int? page;
  final DateTime createdAt;

  const Quote({
    this.id,
    required this.bookId,
    required this.content,
    this.page,
    required this.createdAt,
  });

  Quote copyWith({int? id, String? content, int? page, bool clearPage = false}) {
    return Quote(
      id: id ?? this.id,
      bookId: bookId,
      content: content ?? this.content,
      page: clearPage ? null : (page ?? this.page),
      createdAt: createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'book_id': bookId,
      'content': content,
      'page': page,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Quote.fromMap(Map<String, Object?> m) {
    return Quote(
      id: m['id'] as int?,
      bookId: m['book_id'] as int,
      content: (m['content'] ?? '') as String,
      page: m['page'] as int?,
      createdAt:
          DateTime.tryParse((m['created_at'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}
