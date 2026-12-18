import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../state/library_store.dart';
import '../theme.dart';
import '../widgets/book_tile.dart';
import 'book_detail_screen.dart';

class LibraryTab extends StatefulWidget {
  const LibraryTab({super.key});

  @override
  State<LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends State<LibraryTab> {
  ReadingStatus _status = ReadingStatus.reading;
  bool _searching = false;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(Book book) {
    if (book.id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BookDetailScreen(bookId: book.id!)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LibraryStore>();
    final text = Theme.of(context).textTheme;
    final query = _search.text.trim();
    final searching = _searching && query.isNotEmpty;
    final books = searching ? store.search(query) : store.byStatus(_status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 8, 4),
          child: Row(
            children: [
              Text('책갈피',
                  style: text.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const Spacer(),
              IconButton(
                tooltip: _searching ? '검색 닫기' : '검색',
                icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded),
                onPressed: () => setState(() {
                  _searching = !_searching;
                  if (!_searching) _search.clear();
                }),
              ),
            ],
          ),
        ),
        if (_searching)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: TextField(
              controller: _search,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: '제목이나 지은이로 찾기',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        if (!searching)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: SegmentedButton<ReadingStatus>(
              showSelectedIcon: false,
              segments: ReadingStatus.values
                  .map((s) => ButtonSegment<ReadingStatus>(
                        value: s,
                        label: Text('${s.label} ${store.countOf(s)}'),
                      ))
                  .toList(),
              selected: {_status},
              onSelectionChanged: (s) => setState(() => _status = s.first),
            ),
          ),
        Expanded(
          child: books.isEmpty
              ? _Empty(
                  message: searching
                      ? '찾는 책이 없어요'
                      : _emptyMessage(_status),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                  itemCount: books.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => BookTile(
                    book: books[i],
                    showStatus: searching,
                    onTap: () => _open(books[i]),
                  ),
                ),
        ),
      ],
    );
  }

  String _emptyMessage(ReadingStatus s) {
    switch (s) {
      case ReadingStatus.reading:
        return '지금 읽고 있는 책을\n+ 버튼으로 추가해 보세요';
      case ReadingStatus.finished:
        return '다 읽은 책이 여기에 쌓여요';
      case ReadingStatus.wish:
        return '읽고 싶은 책을 담아 두세요';
    }
  }
}

class _Empty extends StatelessWidget {
  final String message;
  const _Empty({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_stories_outlined,
              size: 48, color: AppColors.line),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.inkSoft, height: 1.5),
          ),
        ],
      ),
    );
  }
}
