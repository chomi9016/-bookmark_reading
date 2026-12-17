enum BookStatus { want, reading, done }

extension BookStatusLabel on BookStatus {
  String get label {
    switch (this) {
      case BookStatus.want:
        return '읽고 싶은 책';
      case BookStatus.reading:
        return '읽는 중';
      case BookStatus.done:
        return '다 읽음';
    }
  }
}

String? dateToStr(DateTime? d) {
  if (d == null) return null;
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}-$m-$day';
}

DateTime? strToDate(Object? s) {
  if (s is! String || s.isEmpty) return null;
  final d = DateTime.tryParse(s);
  if (d == null) return null;
  return DateTime(d.year, d.month, d.day);
}

String dateLabel(DateTime d) {
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year}.$m.$day';
}

DateTime todayDate() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

class Book {
  const Book({
    required this.id,
    required this.title,
    this.author = '',
    this.status = BookStatus.want,
    this.pages = 0,
    this.startDate,
    this.endDate,
    this.rating = 0,
    this.tags = const [],
    this.line = '',
    this.quote = '',
    this.memo = '',
    this.photo,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String author;
  final BookStatus status;
  final int pages;
  final DateTime? startDate;
  final DateTime? endDate;
  final int rating;
  final List<String> tags;
  final String line;
  final String quote;
  final String memo;

  /// 앱 문서 폴더의 photos/ 안 파일 이름 (전체 경로가 아님)
  final String? photo;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'author': author,
        'status': status.name,
        'pages': pages,
        'startDate': dateToStr(startDate),
        'endDate': dateToStr(endDate),
        'rating': rating,
        'tags': tags,
        'line': line,
        'quote': quote,
        'memo': memo,
        'photo': photo,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Book.fromJson(Map<String, dynamic> j) {
    final statusName = j['status']?.toString();
    final status = BookStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => BookStatus.want,
    );
    final created =
        DateTime.tryParse(j['createdAt']?.toString() ?? '') ?? DateTime.now();
    final rating = (j['rating'] as num?)?.toInt() ?? 0;
    return Book(
      id: j['id']?.toString() ?? '',
      title: j['title']?.toString() ?? '',
      author: j['author']?.toString() ?? '',
      status: status,
      pages: (j['pages'] as num?)?.toInt() ?? 0,
      startDate: strToDate(j['startDate']),
      endDate: strToDate(j['endDate']),
      rating: rating < 0 ? 0 : (rating > 5 ? 5 : rating),
      tags: (j['tags'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      line: j['line']?.toString() ?? '',
      quote: j['quote']?.toString() ?? '',
      memo: j['memo']?.toString() ?? '',
      photo: j['photo']?.toString(),
      createdAt: created,
      updatedAt: DateTime.tryParse(j['updatedAt']?.toString() ?? '') ?? created,
    );
  }

  /// 정렬용 기준 날짜: 완독일 > 시작일 > 등록일
  DateTime get sortDate => endDate ?? startDate ?? createdAt;
}
