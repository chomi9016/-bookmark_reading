import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/quote.dart';
import '../state/library_store.dart';
import '../theme.dart';
import '../util/format.dart';
import '../widgets/book_spine.dart';
import '../widgets/quote_editor.dart';
import '../widgets/star_rating.dart';
import 'book_form_screen.dart';

class BookDetailScreen extends StatelessWidget {
  final int bookId;
  const BookDetailScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LibraryStore>();
    final book = store.bookById(bookId);
    if (book == null) {
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }
    final quotes = store.quotesFor(bookId);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: '수정',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => BookFormScreen(initial: book)),
            ),
          ),
          IconButton(
            tooltip: '삭제',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _confirmDelete(context, book),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showQuoteEditor(context, bookId: bookId),
        icon: const Icon(Icons.format_quote_rounded),
        label: const Text('문장 남기기'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
        children: [
          // 머리
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookSpine(title: book.title, width: 72, height: 100),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book.title,
                        style: text.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    if (book.author.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(book.author,
                          style: text.bodyMedium
                              ?.copyWith(color: AppColors.inkSoft)),
                    ],
                    const SizedBox(height: 8),
                    if (formatPeriod(book.startDate, book.endDate).isNotEmpty)
                      Text(
                        formatPeriod(book.startDate, book.endDate),
                        style: text.bodySmall
                            ?.copyWith(color: AppColors.inkSoft),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 상태
          SegmentedButton<ReadingStatus>(
            showSelectedIcon: false,
            segments: ReadingStatus.values
                .map((s) => ButtonSegment(value: s, label: Text(s.label)))
                .toList(),
            selected: {book.status},
            onSelectionChanged: (s) =>
                context.read<LibraryStore>().changeStatus(book, s.first),
          ),
          const SizedBox(height: 16),

          if (book.status == ReadingStatus.reading) ...[
            _ProgressCard(book: book),
            const SizedBox(height: 12),
          ],

          // 별점 + 한 줄 평
          if (book.status != ReadingStatus.wish)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('별점', style: text.titleSmall),
                        const Spacer(),
                        StarRating(
                          rating: book.rating,
                          size: 28,
                          onChanged: (r) =>
                              context.read<LibraryStore>().updateRating(book, r),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    InkWell(
                      onTap: () => _editReview(context, book),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              book.review.isEmpty
                                  ? '한 줄 평을 남겨 보세요'
                                  : book.review,
                              style: text.bodyLarge?.copyWith(
                                color: book.review.isEmpty
                                    ? AppColors.inkSoft
                                    : AppColors.ink,
                                height: 1.5,
                              ),
                            ),
                          ),
                          const Icon(Icons.edit_note_rounded,
                              color: AppColors.inkSoft),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),

          // 문장
          Row(
            children: [
              Text('기억하고 싶은 문장',
                  style: text.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(width: 6),
              Text('${quotes.length}',
                  style: text.titleMedium?.copyWith(color: AppColors.green)),
            ],
          ),
          const SizedBox(height: 10),
          if (quotes.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('아직 남긴 문장이 없어요',
                    style: TextStyle(color: AppColors.inkSoft)),
              ),
            )
          else
            ...quotes.map((q) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _QuoteCard(quote: q),
                )),
        ],
      ),
    );
  }

  Future<void> _editReview(BuildContext context, Book book) async {
    final controller = TextEditingController(text: book.review);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('한 줄 평'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 100,
          maxLines: 3,
          minLines: 1,
          decoration: const InputDecoration(hintText: '이 책을 한 문장으로'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: const Text('저장')),
        ],
      ),
    );
    controller.dispose();
    if (result != null && context.mounted) {
      await context.read<LibraryStore>().updateReview(book, result);
    }
  }

  Future<void> _confirmDelete(BuildContext context, Book book) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('책을 지울까요?'),
        content: const Text('이 책의 별점, 한 줄 평, 남긴 문장이 모두 지워지고 되돌릴 수 없어요.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('취소')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.ribbon),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('지우기'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      final store = context.read<LibraryStore>();
      Navigator.of(context).pop();
      await store.deleteBook(book.id!);
    }
  }
}

class _ProgressCard extends StatefulWidget {
  final Book book;
  const _ProgressCard({required this.book});

  @override
  State<_ProgressCard> createState() => _ProgressCardState();
}

class _ProgressCardState extends State<_ProgressCard> {
  double? _dragValue;

  Future<void> _save(int page) async {
    final store = context.read<LibraryStore>();
    final book = widget.book;
    await store.updateProgress(book, page);
    if (!mounted) return;
    if (book.totalPages > 0 && page >= book.totalPages) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('마지막 쪽까지 읽었어요!'),
          action: SnackBarAction(
            label: '다 읽음으로',
            onPressed: () {
              final latest = store.bookById(book.id!);
              if (latest != null) {
                store.changeStatus(latest, ReadingStatus.finished);
              }
            },
          ),
        ),
      );
    }
  }

  Future<void> _enterPage() async {
    final book = widget.book;
    final controller =
        TextEditingController(text: book.currentPage.toString());
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('어디까지 읽었나요?'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            suffixText: book.totalPages > 0 ? '/ ${book.totalPages}쪽' : '쪽',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
          FilledButton(
            onPressed: () =>
                Navigator.pop(ctx, int.tryParse(controller.text.trim())),
            child: const Text('저장'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) await _save(result);
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final text = Theme.of(context).textTheme;
    final hasTotal = book.totalPages > 0;
    final shown = _dragValue?.round() ?? book.currentPage;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('읽은 쪽수', style: text.titleSmall),
                const Spacer(),
                TextButton.icon(
                  onPressed: _enterPage,
                  icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                  label: Text(hasTotal
                      ? '$shown / ${book.totalPages}쪽'
                      : '$shown쪽'),
                ),
              ],
            ),
            if (hasTotal)
              Slider(
                value: (_dragValue ?? book.currentPage.toDouble())
                    .clamp(0.0, book.totalPages.toDouble()),
                min: 0,
                max: book.totalPages.toDouble(),
                onChanged: (v) => setState(() => _dragValue = v),
                onChangeEnd: (v) {
                  setState(() => _dragValue = null);
                  _save(v.round());
                },
              )
            else
              Padding(
                padding: const EdgeInsets.only(bottom: 8, right: 8),
                child: Text('책 정보 수정에서 전체 쪽수를 넣으면 진행률이 보여요',
                    style: text.bodySmall?.copyWith(color: AppColors.inkSoft)),
              ),
          ],
        ),
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  final Quote quote;
  const _QuoteCard({required this.quote});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () =>
            showQuoteEditor(context, bookId: quote.bookId, quote: quote),
        onLongPress: () => _menu(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.only(left: 12),
                decoration: const BoxDecoration(
                  border: Border(
                    left: BorderSide(color: AppColors.ribbon, width: 2),
                  ),
                ),
                child: Text(quote.content,
                    style: text.bodyLarge?.copyWith(height: 1.6)),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (quote.page != null)
                    Text('p.${quote.page}',
                        style: text.bodySmall
                            ?.copyWith(color: AppColors.inkSoft)),
                  const Spacer(),
                  Text(formatDate(quote.createdAt),
                      style:
                          text.bodySmall?.copyWith(color: AppColors.inkSoft)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _menu(BuildContext context) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.copy_rounded),
              title: const Text('복사'),
              onTap: () => Navigator.pop(ctx, 'copy'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('수정'),
              onTap: () => Navigator.pop(ctx, 'edit'),
            ),
            ListTile(
              leading:
                  const Icon(Icons.delete_outline_rounded, color: AppColors.ribbon),
              title: const Text('삭제', style: TextStyle(color: AppColors.ribbon)),
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) return;
    switch (action) {
      case 'copy':
        await Clipboard.setData(ClipboardData(text: quote.content));
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('문장을 복사했어요')));
        }
        break;
      case 'edit':
        await showQuoteEditor(context, bookId: quote.bookId, quote: quote);
        break;
      case 'delete':
        await context.read<LibraryStore>().deleteQuote(quote.id!);
        break;
    }
  }
}
