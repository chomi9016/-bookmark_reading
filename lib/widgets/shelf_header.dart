import 'package:flutter/material.dart';

import '../models/book.dart';
import '../theme.dart';

/// 상단 보라색 띠: 올해 목표 링 + 올해 다 읽은 책이 꽂히는 책장
class ShelfHeader extends StatelessWidget {
  const ShelfHeader({
    super.key,
    required this.year,
    required this.done,
    required this.goal,
    required this.onGoalTap,
    required this.onBookTap,
  });

  final int year;
  final List<Book> done;
  final int goal;
  final VoidCallback onGoalTap;
  final ValueChanged<Book> onBookTap;

  @override
  Widget build(BuildContext context) {
    final ratio = goal <= 0 ? 0.0 : (done.length / goal).clamp(0.0, 1.0).toDouble();
    final pct = (ratio * 100).round();
    return Container(
      color: plum,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 76,
                      height: 76,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: ratio,
                            strokeWidth: 8,
                            backgroundColor: plumSoft,
                            color: coral,
                          ),
                          Center(
                            child: Text(
                              '$pct%',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$year년 목표',
                            style: const TextStyle(
                                color: Color(0xFFD9C6EA), fontSize: 14),
                          ),
                          Text(
                            '${done.length} / $goal권',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: onGoalTap,
                      style: TextButton.styleFrom(
                          foregroundColor: Colors.white),
                      child: const Text('목표 바꾸기'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 180,
                  child: done.isEmpty
                      ? const Center(
                          child: Text(
                            '올해 다 읽은 책이 여기 꽂혀요.\n첫 권을 기록해 보세요.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFFC9B3DC)),
                          ),
                        )
                      : ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.only(top: 8),
                          itemCount: done.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 3),
                          itemBuilder: (context, i) {
                            final b = done[i];
                            return Align(
                              alignment: Alignment.bottomCenter,
                              child: _Spine(book: b, onTap: () => onBookTap(b)),
                            );
                          },
                        ),
                ),
                Container(
                  height: 12,
                  decoration: const BoxDecoration(
                    color: plumDeep,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(2)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Spine extends StatelessWidget {
  const _Spine({required this.book, required this.onTap});

  final Book book;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = bookColor(book.title + book.author);
    final pages = book.pages > 0 ? book.pages : 250;
    final width = (pages / 9).clamp(28.0, 52.0).toDouble();
    var h = 0;
    for (final c in book.title.codeUnits) {
      h = (h + c) % 50;
    }
    final height = 120.0 + h;
    return Semantics(
      button: true,
      label: '${book.title}, ${book.author}',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: RotatedBox(
            quarterTurns: 1,
            child: Center(
              child: Text(
                book.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: onColor(color),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
