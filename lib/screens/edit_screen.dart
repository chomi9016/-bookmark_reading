import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../data/library.dart';
import '../models/book.dart';
import '../theme.dart';

/// 책 추가·수정 화면. 삭제하면 지운 책을 돌려주어 홈에서 되돌리기를 띄운다.
class EditScreen extends ConsumerStatefulWidget {
  const EditScreen({super.key, this.book});

  final Book? book;

  @override
  ConsumerState<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends ConsumerState<EditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _author;
  late final TextEditingController _pages;
  late final TextEditingController _tags;
  late final TextEditingController _line;
  late final TextEditingController _quote;
  late final TextEditingController _memo;
  late BookStatus _status;
  DateTime? _start;
  DateTime? _end;
  int _rating = 0;
  String? _existingPhoto;
  String? _newPhotoSource;
  bool _saving = false;

  bool get _editing => widget.book != null;

  @override
  void initState() {
    super.initState();
    final b = widget.book;
    _title = TextEditingController(text: b?.title ?? '');
    _author = TextEditingController(text: b?.author ?? '');
    _pages = TextEditingController(
        text: b != null && b.pages > 0 ? '${b.pages}' : '');
    _tags = TextEditingController(text: b?.tags.join(', ') ?? '');
    _line = TextEditingController(text: b?.line ?? '');
    _quote = TextEditingController(text: b?.quote ?? '');
    _memo = TextEditingController(text: b?.memo ?? '');
    _status = b?.status ?? BookStatus.reading;
    _start = b == null ? todayDate() : b.startDate;
    _end = b?.endDate;
    _rating = b?.rating ?? 0;
    _existingPhoto = b?.photo;
  }

  @override
  void dispose() {
    for (final c in [_title, _author, _pages, _tags, _line, _quote, _memo]) {
      c.dispose();
    }
    super.dispose();
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pickDate({required bool isStart}) async {
    final current = isStart ? _start : _end;
    final today = todayDate();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? today,
      firstDate: DateTime(1950),
      lastDate: DateTime(today.year + 1, 12, 31),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _start = picked;
      } else {
        _end = picked;
      }
    });
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final x = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (x == null) return;
      setState(() => _newPhotoSource = x.path);
    } on PlatformException {
      _snack(source == ImageSource.camera
          ? '카메라를 열 수 없어요. 설정에서 카메라 권한을 확인해 주세요.'
          : '사진을 열 수 없어요. 설정에서 사진 권한을 확인해 주세요.');
    } catch (_) {
      _snack('사진을 불러오지 못했어요.');
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final notifier = ref.read(libraryProvider.notifier);
    final now = DateTime.now();
    final id = widget.book?.id ?? notifier.newId();
    String? photo = _existingPhoto;
    try {
      if (_newPhotoSource != null) {
        photo = await notifier.savePhoto(_newPhotoSource!, id);
      }
    } catch (_) {
      _snack('사진을 저장하지 못했어요. 사진 없이 저장합니다.');
    }
    var end = _end;
    if (_status == BookStatus.done && end == null) end = todayDate();
    final book = Book(
      id: id,
      title: _title.text.trim(),
      author: _author.text.trim(),
      status: _status,
      pages: int.tryParse(_pages.text.trim()) ?? 0,
      startDate: _start,
      endDate: _status == BookStatus.done ? end : null,
      rating: _rating,
      tags: _tags.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      line: _line.text.trim(),
      quote: _quote.text.trim(),
      memo: _memo.text.trim(),
      photo: photo,
      createdAt: widget.book?.createdAt ?? now,
      updatedAt: now,
    );
    await notifier.upsert(book);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('이 기록을 지울까요?'),
        content: Text('‘${widget.book!.title}’ 기록이 지워져요. 바로 다음 화면에서 되돌릴 수 있어요.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('취소')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: coral),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('지우기'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(libraryProvider.notifier).delete(widget.book!.id);
    if (!mounted) return;
    Navigator.of(context).pop(widget.book);
  }

  @override
  Widget build(BuildContext context) {
    final lib = ref.watch(libraryProvider);
    final scheme = Theme.of(context).colorScheme;
    String? photoToShow = _newPhotoSource;
    if (photoToShow == null && _existingPhoto != null && lib.docsPath != null) {
      photoToShow = '${lib.docsPath}/photos/$_existingPhoto';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? '기록 고치기' : '책 추가'),
        actions: [
          if (_editing)
            IconButton(
              tooltip: '삭제',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
          TextButton(
            onPressed: _saving ? null : _save,
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            child: const Text('저장',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              children: [
                TextFormField(
                  controller: _title,
                  autofocus: !_editing,
                  decoration: const InputDecoration(labelText: '제목 *'),
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? '제목을 입력해 주세요.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _author,
                  decoration: const InputDecoration(labelText: '저자'),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                SegmentedButton<BookStatus>(
                  showSelectedIcon: false,
                  segments: [
                    for (final s in BookStatus.values)
                      ButtonSegment(value: s, label: Text(s.label)),
                  ],
                  selected: {_status},
                  onSelectionChanged: (sel) => setState(() {
                    _status = sel.first;
                    if (_status == BookStatus.done) _end ??= todayDate();
                    if (_status == BookStatus.reading) _start ??= todayDate();
                  }),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _DateBox(
                        label: '시작한 날',
                        value: _start,
                        onTap: () => _pickDate(isStart: true),
                        onClear: () => setState(() => _start = null),
                      ),
                    ),
                    if (_status == BookStatus.done) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: _DateBox(
                          label: '다 읽은 날',
                          value: _end,
                          onTap: () => _pickDate(isStart: false),
                          onClear: () => setState(() => _end = null),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pages,
                  decoration:
                      const InputDecoration(labelText: '쪽수', suffixText: '쪽'),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const SizedBox(height: 16),
                Text('별점', style: TextStyle(color: scheme.outline)),
                Row(
                  children: [
                    for (var i = 1; i <= 5; i++)
                      IconButton(
                        tooltip: '별 $i개',
                        iconSize: 32,
                        onPressed: () =>
                            setState(() => _rating = _rating == i ? 0 : i),
                        icon: Icon(
                          i <= _rating ? Icons.star : Icons.star_border,
                          color: i <= _rating ? coral : scheme.outline,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _line,
                  decoration: const InputDecoration(labelText: '한 줄 평'),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _quote,
                  decoration:
                      const InputDecoration(labelText: '기억하고 싶은 문장'),
                  minLines: 2,
                  maxLines: 6,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _tags,
                  decoration: const InputDecoration(
                    labelText: '태그',
                    hintText: '쉼표로 구분 (예: 소설, 수업 자료)',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _memo,
                  decoration: const InputDecoration(labelText: '메모'),
                  minLines: 3,
                  maxLines: 10,
                ),
                const SizedBox(height: 20),
                Text('사진 (표지나 책 속 한 페이지)',
                    style: TextStyle(color: scheme.outline)),
                const SizedBox(height: 8),
                if (photoToShow != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(photoToShow),
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox(
                        height: 60,
                        child: Center(child: Text('사진을 불러오지 못했어요.')),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => setState(() {
                        _newPhotoSource = null;
                        _existingPhoto = null;
                      }),
                      icon: const Icon(Icons.close),
                      label: const Text('사진 빼기'),
                    ),
                  ),
                ],
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickPhoto(ImageSource.camera),
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: const Text('카메라'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickPhoto(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('앨범'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DateBox extends StatelessWidget {
  const _DateBox({
    required this.label,
    required this.value,
    required this.onTap,
    required this.onClear,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: value == null
              ? const Icon(Icons.calendar_today_outlined, size: 20)
              : IconButton(
                  tooltip: '지우기',
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: onClear,
                ),
        ),
        child: Text(value == null ? '선택 안 함' : dateLabel(value!)),
      ),
    );
  }
}
