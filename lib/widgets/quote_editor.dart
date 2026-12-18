import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/quote.dart';
import '../state/library_store.dart';

/// 기억하고 싶은 문장 추가 / 수정 시트
Future<void> showQuoteEditor(
  BuildContext context, {
  required int bookId,
  Quote? quote,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    builder: (_) => ChangeNotifierProvider.value(
      value: context.read<LibraryStore>(),
      child: _QuoteEditor(bookId: bookId, quote: quote),
    ),
  );
}

class _QuoteEditor extends StatefulWidget {
  final int bookId;
  final Quote? quote;

  const _QuoteEditor({required this.bookId, this.quote});

  @override
  State<_QuoteEditor> createState() => _QuoteEditorState();
}

class _QuoteEditorState extends State<_QuoteEditor> {
  late final TextEditingController _content;
  late final TextEditingController _page;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _content = TextEditingController(text: widget.quote?.content ?? '');
    _page = TextEditingController(text: widget.quote?.page?.toString() ?? '');
  }

  @override
  void dispose() {
    _content.dispose();
    _page.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _content.text.trim();
    if (text.isEmpty || _saving) return;
    setState(() => _saving = true);
    final page = int.tryParse(_page.text.trim());
    final store = context.read<LibraryStore>();
    final existing = widget.quote;
    if (existing == null) {
      await store.addQuote(Quote(
        bookId: widget.bookId,
        content: text,
        page: page,
        createdAt: DateTime.now(),
      ));
    } else {
      await store.updateQuote(
        existing.copyWith(content: text, page: page, clearPage: page == null),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.quote == null ? '기억하고 싶은 문장' : '문장 수정',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _content,
            autofocus: true,
            minLines: 3,
            maxLines: 8,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(hintText: '마음에 남은 문장을 적어 주세요'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _page,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              hintText: '쪽수 (선택)',
              prefixIcon: Icon(Icons.bookmark_border_rounded),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed:
                _content.text.trim().isEmpty || _saving ? null : _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            child: const Text('저장'),
          ),
        ],
      ),
    );
  }
}
