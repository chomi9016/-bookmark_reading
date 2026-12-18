import 'package:flutter/foundation.dart';

import '../data/app_database.dart';
import '../models/book.dart';
import '../models/quote.dart';

/// 앱 전체 독서 기록 상태 (ChangeNotifier + Provider)
class LibraryStore extends ChangeNotifier {
  List<Book> _books = [];
  List<Quote> _quotes = [];
  bool _loaded = false;
  String? _error;

  bool get loaded => _loaded;
  String? get error => _error;
  List<Book> get books => List.unmodifiable(_books);

  Future<void> load() async {
    try {
      final db = await AppDatabase.instance;
      final bookRows = await db.query('books', orderBy: 'created_at DESC');
      final quoteRows = await db.query('quotes', orderBy: 'created_at DESC');
      _books = bookRows.map(Book.fromMap).toList();
      _quotes = quoteRows.map(Quote.fromMap).toList();
      _error = null;
    } catch (e) {
      _error = '기록을 불러오지 못했어요.\n$e';
    }
    _loaded = true;
    notifyListeners();
  }

  // ---------- 조회 ----------

  Book? bookById(int id) {
    for (final b in _books) {
      if (b.id == id) return b;
    }
    return null;
  }

  int countOf(ReadingStatus status) =>
      _books.where((b) => b.status == status).length;

  List<Book> byStatus(ReadingStatus status) {
    final list = _books.where((b) => b.status == status).toList();
    int cmpDate(DateTime? a, DateTime? b) =>
        (b ?? DateTime(1900)).compareTo(a ?? DateTime(1900));
    switch (status) {
      case ReadingStatus.finished:
        list.sort((a, b) => cmpDate(a.endDate ?? a.createdAt, b.endDate ?? b.createdAt));
        break;
      case ReadingStatus.reading:
        list.sort((a, b) =>
            cmpDate(a.startDate ?? a.createdAt, b.startDate ?? b.createdAt));
        break;
      case ReadingStatus.wish:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }
    return list;
  }

  List<Book> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return _books
        .where((b) =>
            b.title.toLowerCase().contains(q) ||
            b.author.toLowerCase().contains(q))
        .toList();
  }

  List<Quote> quotesFor(int bookId) {
    final list = _quotes.where((q) => q.bookId == bookId).toList();
    list.sort((a, b) {
      if (a.page != null && b.page != null) return a.page!.compareTo(b.page!);
      return a.createdAt.compareTo(b.createdAt);
    });
    return list;
  }

  List<Quote> get allQuotes {
    final list = List<Quote>.from(_quotes);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  int get quoteCount => _quotes.length;

  // ---------- 책 ----------

  /// 상태에 맞게 날짜와 쪽수를 정리한다.
  Book _normalize(Book b) {
    final today = DateTime.now();
    var out = b;
    if (out.status == ReadingStatus.reading && out.startDate == null) {
      out = out.copyWith(startDate: today);
    }
    if (out.status == ReadingStatus.finished) {
      if (out.endDate == null) out = out.copyWith(endDate: today);
      if (out.totalPages > 0) out = out.copyWith(currentPage: out.totalPages);
    }
    if (out.totalPages > 0 && out.currentPage > out.totalPages) {
      out = out.copyWith(currentPage: out.totalPages);
    }
    if (out.currentPage < 0) out = out.copyWith(currentPage: 0);
    return out;
  }

  Future<Book> addBook(Book book) async {
    final db = await AppDatabase.instance;
    final normalized = _normalize(book);
    final map = normalized.toMap()..remove('id');
    final id = await db.insert('books', map);
    final saved = normalized.copyWith(id: id);
    _books.insert(0, saved);
    notifyListeners();
    return saved;
  }

  Future<void> updateBook(Book book) async {
    if (book.id == null) return;
    final db = await AppDatabase.instance;
    final normalized = _normalize(book);
    await db.update('books', normalized.toMap(),
        where: 'id = ?', whereArgs: [book.id]);
    final i = _books.indexWhere((b) => b.id == book.id);
    if (i >= 0) _books[i] = normalized;
    notifyListeners();
  }

  Future<void> deleteBook(int id) async {
    final db = await AppDatabase.instance;
    await db.delete('quotes', where: 'book_id = ?', whereArgs: [id]);
    await db.delete('books', where: 'id = ?', whereArgs: [id]);
    _books.removeWhere((b) => b.id == id);
    _quotes.removeWhere((q) => q.bookId == id);
    notifyListeners();
  }

  Future<void> changeStatus(Book book, ReadingStatus status) async {
    if (book.status == status) return;
    var next = book.copyWith(status: status);
    if (status == ReadingStatus.wish) {
      next = next.copyWith(startDate: null, endDate: null, currentPage: 0);
    } else if (status == ReadingStatus.reading) {
      next = next.copyWith(endDate: null);
    }
    await updateBook(next);
  }

  Future<void> updateProgress(Book book, int page) async {
    await updateBook(book.copyWith(currentPage: page));
  }

  Future<void> updateRating(Book book, int rating) async {
    await updateBook(book.copyWith(rating: rating.clamp(0, 5)));
  }

  Future<void> updateReview(Book book, String review) async {
    await updateBook(book.copyWith(review: review.trim()));
  }

  // ---------- 문장 ----------

  Future<void> addQuote(Quote quote) async {
    final db = await AppDatabase.instance;
    final map = quote.toMap()..remove('id');
    final id = await db.insert('quotes', map);
    _quotes.insert(0, quote.copyWith(id: id));
    notifyListeners();
  }

  Future<void> updateQuote(Quote quote) async {
    if (quote.id == null) return;
    final db = await AppDatabase.instance;
    await db.update('quotes', quote.toMap(),
        where: 'id = ?', whereArgs: [quote.id]);
    final i = _quotes.indexWhere((q) => q.id == quote.id);
    if (i >= 0) _quotes[i] = quote;
    notifyListeners();
  }

  Future<void> deleteQuote(int id) async {
    final db = await AppDatabase.instance;
    await db.delete('quotes', where: 'id = ?', whereArgs: [id]);
    _quotes.removeWhere((q) => q.id == id);
    notifyListeners();
  }
}
