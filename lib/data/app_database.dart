import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// 휴대폰 내부 저장소(SQLite)에 독서 기록을 저장한다.
/// 별도 권한이 필요 없는 앱 전용 폴더를 사용한다.
class AppDatabase {
  AppDatabase._();

  static Database? _db;

  static Future<Database> get instance async {
    final existing = _db;
    if (existing != null) return existing;

    final dir = await getDatabasesPath();
    final db = await openDatabase(
      p.join(dir, 'bookmark_reading.db'),
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE books (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            author TEXT NOT NULL DEFAULT '',
            status TEXT NOT NULL,
            rating INTEGER NOT NULL DEFAULT 0,
            review TEXT NOT NULL DEFAULT '',
            start_date TEXT,
            end_date TEXT,
            total_pages INTEGER NOT NULL DEFAULT 0,
            current_page INTEGER NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE quotes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
            content TEXT NOT NULL,
            page INTEGER,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('CREATE INDEX idx_quotes_book ON quotes(book_id)');
      },
    );
    _db = db;
    return db;
  }
}
