import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../models/book.dart';

class LibraryState {
  const LibraryState({
    this.books = const [],
    this.goal = 24,
    this.loaded = false,
    this.docsPath,
  });

  final List<Book> books;
  final int goal;
  final bool loaded;
  final String? docsPath;

  LibraryState copyWith({List<Book>? books, int? goal}) => LibraryState(
        books: books ?? this.books,
        goal: goal ?? this.goal,
        loaded: loaded,
        docsPath: docsPath,
      );

  String? photoPath(Book b) {
    if (b.photo == null || docsPath == null) return null;
    return '$docsPath/photos/${b.photo}';
  }

  List<Book> doneIn(int year) {
    final list = books
        .where((b) => b.status == BookStatus.done && b.endDate?.year == year)
        .toList();
    list.sort((a, b) => a.endDate!.compareTo(b.endDate!));
    return list;
  }
}

final libraryProvider =
    NotifierProvider<LibraryNotifier, LibraryState>(LibraryNotifier.new);

class LibraryNotifier extends Notifier<LibraryState> {
  Directory? _dir;
  Future<void> _writing = Future.value();
  int _seq = 0;

  @override
  LibraryState build() {
    _load();
    return const LibraryState();
  }

  File get _file => File('${_dir!.path}/library.json');
  Directory get _photoDir => Directory('${_dir!.path}/photos');

  Future<void> _load() async {
    _dir = await getApplicationDocumentsDirectory();
    var books = <Book>[];
    var goal = 24;
    try {
      if (await _file.exists()) {
        final j = jsonDecode(await _file.readAsString());
        if (j is Map) {
          goal = (j['goal'] as num?)?.toInt() ?? 24;
          books = ((j['books'] as List?) ?? const [])
              .whereType<Map>()
              .map((m) => Book.fromJson(Map<String, dynamic>.from(m)))
              .where((b) => b.id.isNotEmpty && b.title.isNotEmpty)
              .toList();
        }
      }
    } catch (_) {
      // 파일이 깨졌으면 덮어쓰기 전에 따로 보관해 둔다.
      try {
        await _file.copy('${_dir!.path}/library.broken.json');
      } catch (_) {}
    }
    state = LibraryState(
      books: books,
      goal: goal,
      loaded: true,
      docsPath: _dir!.path,
    );
    unawaited(_cleanOrphanPhotos(books));
  }

  Future<void> _cleanOrphanPhotos(List<Book> books) async {
    try {
      if (!await _photoDir.exists()) return;
      final used = books.map((b) => b.photo).whereType<String>().toSet();
      await for (final e in _photoDir.list()) {
        final name = e.uri.pathSegments.last;
        if (e is File && !used.contains(name)) await e.delete();
      }
    } catch (_) {}
  }

  Future<void> _save() {
    final data = jsonEncode({
      'app': 'bookmark_reading',
      'version': 1,
      'goal': state.goal,
      'books': state.books.map((b) => b.toJson()).toList(),
    });
    _writing = _writing.then((_) async {
      if (_dir == null) return;
      final tmp = File('${_file.path}.tmp');
      await tmp.writeAsString(data, flush: true);
      await tmp.rename(_file.path);
    }).catchError((_) {});
    return _writing;
  }

  String newId() =>
      'b${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}${(_seq++).toRadixString(36)}';

  Future<void> upsert(Book book) {
    final list = [...state.books.where((b) => b.id != book.id), book];
    state = state.copyWith(books: list);
    return _save();
  }

  /// 사진 파일은 되돌리기를 위해 바로 지우지 않고, 다음 실행 때 정리한다.
  Future<void> delete(String id) {
    state =
        state.copyWith(books: state.books.where((b) => b.id != id).toList());
    return _save();
  }

  Future<void> setGoal(int goal) {
    state = state.copyWith(goal: goal < 1 ? 1 : goal);
    return _save();
  }

  /// 고른 사진을 앱 폴더로 복사하고 파일 이름을 돌려준다.
  Future<String> savePhoto(String sourcePath, String bookId) async {
    if (!await _photoDir.exists()) await _photoDir.create(recursive: true);
    final dot = sourcePath.lastIndexOf('.');
    final ext = dot >= 0 && sourcePath.length - dot <= 5
        ? sourcePath.substring(dot)
        : '.jpg';
    final name = '${bookId}_${DateTime.now().millisecondsSinceEpoch}$ext';
    await File(sourcePath).copy('${_photoDir.path}/$name');
    return name;
  }

  Future<File> exportBackup() async {
    await _writing;
    final now = DateTime.now();
    final stamp = dateToStr(now)!.replaceAll('-', '');
    final out = File('${(await getTemporaryDirectory()).path}/bookmark_backup_$stamp.json');
    await out.writeAsString(const JsonEncoder.withIndent('  ').convert({
      'app': 'bookmark_reading',
      'version': 1,
      'exportedAt': now.toIso8601String(),
      'goal': state.goal,
      'books': state.books.map((b) => b.toJson()).toList(),
    }));
    return out;
  }

  /// 백업을 합친다. 같은 책(id)은 백업 내용으로 바꾸고, 나머지 기록은 그대로 둔다.
  /// 가져온 권수를 돌려준다. 형식이 맞지 않으면 FormatException.
  Future<int> importBackup(String text) async {
    final j = jsonDecode(text);
    if (j is! Map || j['app'] != 'bookmark_reading' || j['books'] is! List) {
      throw const FormatException('not a bookmark backup');
    }
    final incoming = (j['books'] as List)
        .whereType<Map>()
        .map((m) => Book.fromJson(Map<String, dynamic>.from(m)))
        .where((b) => b.id.isNotEmpty && b.title.isNotEmpty)
        .toList();
    final ids = incoming.map((b) => b.id).toSet();
    final merged = [
      ...state.books.where((b) => !ids.contains(b.id)),
      ...incoming,
    ];
    final goal = (j['goal'] as num?)?.toInt();
    state = state.copyWith(books: merged, goal: goal ?? state.goal);
    await _save();
    return incoming.length;
  }
}
