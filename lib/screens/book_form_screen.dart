import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../state/library_store.dart';
import '../theme.dart';
import '../util/format.dart';
import '../widgets/star_rating.dart';

/// 책 추가 / 수정. 새로 추가하면 저장된 책 id를 돌려준다.
class BookFormScreen extends StatefulWidget {
  final Book? initial;
  const BookFormScreen({super.key, this.initial});

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _author;
  late final TextEditingController _total;
  late final TextEditingController _current;
  late final TextEditingController _review;
  late ReadingStatus _status;
  late int _rating;
  DateTime? _start;
  DateTime? _end;
  bool _saving = false;

  bool get _editing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final b = widget.initial;
    _title = TextEditingController(text: b?.title ?? '');
    _author = TextEditingController(text: b?.author ?? '');
    _total = TextEditingController(
        text: (b != null && b.totalPages > 0) ? '${b.totalPages}' : '');
    _current = TextEditingController(
        text: (b != null && b.currentPage > 0) ? '${b.currentPage}' : '');
    _review = TextEditingController(text: b?.review ?? '');
    _status = b?.status ?? ReadingStatus.reading;
    _rating = b?.rating ?? 0;
    _start = b?.startDate;
    _end = b?.endDate;
  }

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _total.dispose();
    _current.dispose();
    _review.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool start}) async {
    final now = DateTime.now();
    final initial = (start ? _start : _end) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked != null) {
      setState(() {
        if (start) {
          _start = picked;
        } else {
          _end = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final store = context.read<LibraryStore>();
    final total = int.tryParse(_total.text.trim()) ?? 0;
    final current = int.tryParse(_current.text.trim()) ?? 0;
    final base = widget.initial;

    final book = Book(
      id: base?.id,
      title: _title.text.trim(),
      author: _author.text.trim(),
      status: _status,
      rating: _status == ReadingStatus.wish ? 0 : _rating,
      review: _status == ReadingStatus.wish ? '' : _review.text.trim(),
      startDate: _status == ReadingStatus.wish ? null : _start,
      endDate: _status == ReadingStatus.finished ? _end : null,
      totalPages: total,
      currentPage: _status == ReadingStatus.wish ? 0 : current,
      createdAt: base?.createdAt ?? DateTime.now(),
    );

    if (base == null) {
      final saved = await store.addBook(book);
      if (mounted) Navigator.of(context).pop(saved.id);
    } else {
      await store.updateBook(book);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final showReading = _status != ReadingStatus.wish;

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? '책 정보 수정' : '책 추가'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: const Text('저장'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            SegmentedButton<ReadingStatus>(
              showSelectedIcon: false,
              segments: ReadingStatus.values
                  .map((s) => ButtonSegment(value: s, label: Text(s.label)))
                  .toList(),
              selected: {_status},
              onSelectionChanged: (s) => setState(() => _status = s.first),
            ),
            const SizedBox(height: 20),
            _label(text, '제목'),
            TextFormField(
              controller: _title,
              autofocus: !_editing,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(hintText: '책 제목'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? '제목을 적어 주세요' : null,
            ),
            const SizedBox(height: 14),
            _label(text, '지은이'),
            TextFormField(
              controller: _author,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(hintText: '선택'),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label(text, '전체 쪽수'),
                      TextFormField(
                        controller: _total,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        decoration: const InputDecoration(suffixText: '쪽'),
                      ),
                    ],
                  ),
                ),
                if (_status == ReadingStatus.reading) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label(text, '읽은 쪽수'),
                        TextFormField(
                          controller: _current,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          decoration: const InputDecoration(suffixText: '쪽'),
                          validator: (v) {
                            final t = int.tryParse(_total.text.trim()) ?? 0;
                            final c = int.tryParse((v ?? '').trim()) ?? 0;
                            if (t > 0 && c > t) return '전체 쪽수보다 커요';
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            if (showReading) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _DateField(
                      label: '시작한 날',
                      value: _start,
                      onTap: () => _pickDate(start: true),
                      onClear: () => setState(() => _start = null),
                    ),
                  ),
                  if (_status == ReadingStatus.finished) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DateField(
                        label: '다 읽은 날',
                        value: _end,
                        onTap: () => _pickDate(start: false),
                        onClear: () => setState(() => _end = null),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text('별점', style: text.titleSmall),
                  const Spacer(),
                  StarRating(
                    rating: _rating,
                    size: 30,
                    onChanged: (r) => setState(() => _rating = r),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _label(text, '한 줄 평'),
              TextFormField(
                controller: _review,
                maxLength: 100,
                maxLines: 3,
                minLines: 1,
                decoration: const InputDecoration(hintText: '이 책을 한 문장으로'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _label(TextTheme text, String s) => Padding(
        padding: const EdgeInsets.only(bottom: 6, left: 2),
        child: Text(s,
            style: text.labelLarge?.copyWith(color: AppColors.inkSoft)),
      );
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 2),
          child: Text(label,
              style: text.labelLarge?.copyWith(color: AppColors.inkSoft)),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: InputDecorator(
            decoration: InputDecoration(
              suffixIcon: value == null
                  ? const Icon(Icons.calendar_today_outlined, size: 18)
                  : IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: onClear,
                    ),
            ),
            child: Text(
              value == null ? '저장 시 오늘' : formatDate(value),
              style: TextStyle(
                color: value == null ? AppColors.inkSoft : AppColors.ink,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
