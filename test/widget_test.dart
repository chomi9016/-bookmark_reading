import 'package:flutter_test/flutter_test.dart';
import 'package:bookmark_reading/models/book.dart';

void main() {
  test('진행률 계산', () {
    final b = Book(
      title: '테스트',
      totalPages: 200,
      currentPage: 50,
      createdAt: DateTime(2026, 1, 1),
    );
    expect(b.progress, 0.25);
  });

  test('저장 형식 왕복', () {
    final b = Book(
      id: 3,
      title: '책',
      status: ReadingStatus.finished,
      rating: 4,
      createdAt: DateTime(2026, 1, 1),
    );
    final back = Book.fromMap(b.toMap());
    expect(back.status, ReadingStatus.finished);
    expect(back.rating, 4);
  });
}
