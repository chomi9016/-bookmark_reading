import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/library_store.dart';
import '../theme.dart';
import '../util/format.dart';
import 'book_detail_screen.dart';

/// 모든 책에서 남긴 문장 모아보기
class QuotesTab extends StatefulWidget {
  const QuotesTab({super.key});

  @override
  State<QuotesTab> createState() => _QuotesTabState();
}

class _QuotesTabState extends State<QuotesTab> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LibraryStore>();
    final text = Theme.of(context).textTheme;
    final q = _search.text.trim().toLowerCase();
    final quotes = store.allQuotes.where((quote) {
      if (q.isEmpty) return true;
      final book = store.bookById(quote.bookId);
      return quote.content.toLowerCase().contains(q) ||
          (book?.title.toLowerCase().contains(q) ?? false);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
          child: Row(
            children: [
              Text('문장',
                  style: text.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              Text('${store.quoteCount}',
                  style: text.titleLarge?.copyWith(color: AppColors.green)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: TextField(
            controller: _search,
            decoration: const InputDecoration(
              hintText: '문장이나 책 제목으로 찾기',
              prefixIcon: Icon(Icons.search_rounded),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Expanded(
          child: quotes.isEmpty
              ? Center(
                  child: Text(
                    store.quoteCount == 0
                        ? '책 화면에서 기억하고 싶은 문장을\n남기면 여기에 모여요'
                        : '찾는 문장이 없어요',
                    textAlign: TextAlign.center,
                    style:
                        const TextStyle(color: AppColors.inkSoft, height: 1.5),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  itemCount: quotes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final quote = quotes[i];
                    final book = store.bookById(quote.bookId);
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                BookDetailScreen(bookId: quote.bookId),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.format_quote_rounded,
                                  color: AppColors.ribbon, size: 22),
                              const SizedBox(height: 4),
                              Text(quote.content,
                                  style: text.bodyLarge?.copyWith(height: 1.65)),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      [
                                        book?.title ?? '',
                                        if (quote.page != null) 'p.${quote.page}',
                                      ].where((s) => s.isNotEmpty).join(' · '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: text.bodySmall?.copyWith(
                                          color: AppColors.green,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  Text(formatDate(quote.createdAt),
                                      style: text.bodySmall
                                          ?.copyWith(color: AppColors.inkSoft)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
