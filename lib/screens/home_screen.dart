import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../data/library.dart';
import '../models/book.dart';
import '../theme.dart';
import '../widgets/book_tile.dart';
import '../widgets/shelf_header.dart';
import 'edit_screen.dart';

enum SortMode { recent, rating, title }

extension on SortMode {
  String get label {
    switch (this) {
      case SortMode.recent:
        return '최근 순';
      case SortMode.rating:
        return '별점 높은 순';
      case SortMode.title:
        return '제목 순';
    }
  }
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  BookStatus? _filter;
  String _query = '';
  SortMode _sort = SortMode.recent;
  final _moreKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final lib = ref.watch(libraryProvider);
    final year = DateTime.now().year;
    final done = lib.doneIn(year);

    return Scaffold(
      appBar: AppBar(
        title: const Text('책갈피',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 24)),
        actions: [
          PopupMenuButton<SortMode>(
            tooltip: '정렬',
            icon: const Icon(Icons.sort),
            initialValue: _sort,
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => SortMode.values
                .map((s) => PopupMenuItem(value: s, child: Text(s.label)))
                .toList(),
          ),
          PopupMenuButton<String>(
            key: _moreKey,
            tooltip: '더 보기',
            onSelected: (v) {
              if (v == 'export') _export();
              if (v == 'import') _import();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'export', child: Text('백업 파일 내보내기')),
              PopupMenuItem(value: 'import', child: Text('백업 파일 가져오기')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEdit(null),
        icon: const Icon(Icons.add),
        label: const Text('책 추가'),
      ),
      body: !lib.loaded
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(builder: (context, c) {
              final side = math.max(16.0, (c.maxWidth - 900) / 2);
              final list = _visible(lib.books);
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: ShelfHeader(
                      year: year,
                      done: done,
                      goal: lib.goal,
                      onGoalTap: () => _editGoal(lib.goal),
                      onBookTap: _openEdit,
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(side, 20, side, 0),
                    sliver: SliverList.list(children: [
                      _Stats(books: lib.books, done: done),
                      const SizedBox(height: 16),
                      _Months(done: done),
                      const SizedBox(height: 20),
                      _filters(lib.books),
                      const SizedBox(height: 12),
                      TextField(
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: '제목·저자·태그 검색',
                          isDense: true,
                        ),
                        textInputAction: TextInputAction.search,
                        onChanged: (v) => setState(() => _query = v),
                      ),
                      const SizedBox(height: 12),
                    ]),
                  ),
                  if (list.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 48),
                        child: Text(
                          lib.books.isEmpty
                              ? '아직 기록이 없어요.\n아래 ‘책 추가’ 버튼으로 첫 책을 등록해 보세요.'
                              : _query.isNotEmpty
                                  ? '검색 결과가 없어요.'
                                  : '이 목록은 비어 있어요.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.outline),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: side),
                      sliver: SliverList.builder(
                        itemCount: list.length,
                        itemBuilder: (context, i) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: BookTile(
                            book: list[i],
                            photoPath: lib.photoPath(list[i]),
                            onTap: () => _openEdit(list[i]),
                          ),
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              );
            }),
    );
  }

  List<Book> _visible(List<Book> books) {
    final q = _query.trim().toLowerCase();
    final list = books.where((b) {
      if (_filter != null && b.status != _filter) return false;
      if (q.isEmpty) return true;
      return [b.title, b.author, ...b.tags].join(' ').toLowerCase().contains(q);
    }).toList();
    switch (_sort) {
      case SortMode.title:
        list.sort((a, b) => a.title.compareTo(b.title));
        break;
      case SortMode.rating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case SortMode.recent:
        list.sort((a, b) {
          final ra = a.status == BookStatus.reading ? 1 : 0;
          final rb = b.status == BookStatus.reading ? 1 : 0;
          if (ra != rb) return rb - ra;
          return b.sortDate.compareTo(a.sortDate);
        });
        break;
    }
    return list;
  }

  Widget _filters(List<Book> books) {
    int count(BookStatus? s) =>
        s == null ? books.length : books.where((b) => b.status == s).length;
    final items = <(BookStatus?, String)>[
      (null, '전체'),
      (BookStatus.reading, BookStatus.reading.label),
      (BookStatus.done, BookStatus.done.label),
      (BookStatus.want, BookStatus.want.label),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final it in items)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text('${it.$2} ${count(it.$1)}'),
                selected: _filter == it.$1,
                onSelected: (_) => setState(() => _filter = it.$1),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _openEdit(Book? book) async {
    final deleted = await Navigator.of(context).push<Book>(
      MaterialPageRoute(builder: (_) => EditScreen(book: book)),
    );
    if (deleted == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text('‘${deleted.title}’ 기록을 지웠어요.'),
      action: SnackBarAction(
        label: '되돌리기',
        onPressed: () => ref.read(libraryProvider.notifier).upsert(deleted),
      ),
    ));
  }

  Future<void> _editGoal(int current) async {
    final ctrl = TextEditingController(text: '$current');
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('올해 몇 권 읽을까요?'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(suffixText: '권'),
          onSubmitted: (v) => Navigator.pop(ctx, int.tryParse(v)),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, int.tryParse(ctrl.text)),
            child: const Text('확인'),
          ),
        ],
      ),
    );
    if (result != null && result > 0) {
      await ref.read(libraryProvider.notifier).setGoal(result);
    }
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _export() async {
    try {
      final file = await ref.read(libraryProvider.notifier).exportBackup();
      // iPad는 공유 창 위치(sharePositionOrigin)가 없으면 앱이 종료된다.
      final box = _moreKey.currentContext?.findRenderObject() as RenderBox?;
      final size = MediaQuery.sizeOf(context);
      final origin = box != null && box.hasSize
          ? box.localToGlobal(Offset.zero) & box.size
          : Rect.fromLTWH(size.width - 60, 0, 48, 48);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/json')],
        subject: '책갈피 백업',
        sharePositionOrigin: origin,
      );
    } catch (_) {
      _snack('백업 파일을 만들지 못했어요.');
    }
  }

  Future<void> _import() async {
    try {
      final res = await FilePicker.platform
          .pickFiles(type: FileType.any, withData: true);
      if (res == null || res.files.isEmpty) return;
      final f = res.files.single;
      String text;
      if (f.bytes != null) {
        text = utf8.decode(f.bytes!);
      } else if (f.path != null) {
        text = await File(f.path!).readAsString();
      } else {
        return;
      }
      final n = await ref.read(libraryProvider.notifier).importBackup(text);
      _snack('$n권의 기록을 가져왔어요.');
    } on FormatException {
      _snack('책갈피 백업 파일이 아니에요.');
    } catch (_) {
      _snack('파일을 열지 못했어요.');
    }
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.books, required this.done});

  final List<Book> books;
  final List<Book> done;

  @override
  Widget build(BuildContext context) {
    final pages = done.fold<int>(0, (s, b) => s + b.pages);
    final rated = done.where((b) => b.rating > 0).toList();
    final avg = rated.isEmpty
        ? '–'
        : (rated.fold<int>(0, (s, b) => s + b.rating) / rated.length)
            .toStringAsFixed(1);
    final reading = books.where((b) => b.status == BookStatus.reading).length;
    final want = books.where((b) => b.status == BookStatus.want).length;
    final items = [
      ('${done.length}권', '올해 다 읽은 책'),
      ('${_comma(pages)}쪽', '올해 읽은 쪽수'),
      (avg, '평균 별점'),
      ('$reading권', '지금 읽는 중'),
      ('$want권', '읽고 싶은 책'),
    ];
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth >= 640 ? 5 : (c.maxWidth >= 420 ? 3 : 2);
      final w = (c.maxWidth - (cols - 1) * 10) / cols;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final it in items)
            Container(
              width: w,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(it.$1,
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w700)),
                  Text(it.$2,
                      style: TextStyle(fontSize: 13, color: scheme.outline)),
                ],
              ),
            ),
        ],
      );
    });
  }

  static String _comma(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

class _Months extends StatelessWidget {
  const _Months({required this.done});

  final List<Book> done;

  @override
  Widget build(BuildContext context) {
    final counts = List<int>.filled(12, 0);
    for (final b in done) {
      counts[b.endDate!.month - 1]++;
    }
    final mx = counts.fold<int>(1, (m, n) => n > m ? n : m);
    final now = DateTime.now().month - 1;
    final scheme = Theme.of(context).colorScheme;
    final barColor = Theme.of(context).brightness == Brightness.light
        ? plum
        : const Color(0xFFB48ED4);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('월별 완독',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 12; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(counts[i] == 0 ? '' : '${counts[i]}',
                              style: const TextStyle(fontSize: 12)),
                          const SizedBox(height: 2),
                          Container(
                            height: math.max(2.0, 80.0 * counts[i] / mx),
                            decoration: BoxDecoration(
                              color: i == now ? coral : barColor,
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(4)),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text('${i + 1}',
                              style: TextStyle(
                                  fontSize: 12, color: scheme.outline)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
