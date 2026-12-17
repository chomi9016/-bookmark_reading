import 'package:bookmark_reading/models/book.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('책 기록을 JSON으로 저장했다가 그대로 읽어 온다', () {
    final now = DateTime(2026, 12, 17, 9);
    final book = Book(
      id: 'b1',
      title: '소년이 온다',
      author: '한강',
      status: BookStatus.done,
      pages: 216,
      startDate: DateTime(2026, 3, 2),
      endDate: DateTime(2026, 3, 10),
      rating: 5,
      tags: const ['소설'],
      createdAt: now,
      updatedAt: now,
    );
    final copy = Book.fromJson(book.toJson());
    expect(copy.title, book.title);
    expect(copy.status, BookStatus.done);
    expect(copy.endDate, DateTime(2026, 3, 10));
    expect(copy.tags, ['소설']);
  });
}
