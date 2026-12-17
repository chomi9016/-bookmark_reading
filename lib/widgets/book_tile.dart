import 'dart:io';

import 'package:flutter/material.dart';

import '../models/book.dart';
import '../theme.dart';

class BookTile extends StatelessWidget {
  const BookTile({
    super.key,
    required this.book,
    required this.photoPath,
    required this.onTap,
  });

  final Book book;
  final String? photoPath;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = bookColor(book.title + book.author);
    final meta = <String>[
      if (book.author.isNotEmpty) book.author,
      if (book.pages > 0) '${book.pages}쪽',
      if (book.status == BookStatus.done && book.endDate != null)
        '${dateLabel(book.endDate!)} 완독',
      if (book.status == BookStatus.reading && book.startDate != null)
        '${dateLabel(book.startDate!)}부터',
    ].join(' · ');

    Widget leading = Container(
      width: 14,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
    if (photoPath != null) {
      leading = ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.file(
          File(photoPath!),
          width: 56,
          height: 80,
          fit: BoxFit.cover,
          cacheWidth: 168,
          errorBuilder: (_, __, ___) => Container(width: 14, color: color),
        ),
      );
    }

    return Material(
      color: Theme.of(context).brightness == Brightness.light
          ? Colors.white
          : const Color(0xFF211729),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                leading,
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      if (meta.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(meta,
                              style: TextStyle(
                                  fontSize: 13, color: scheme.outline)),
                        ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _StatusChip(status: book.status),
                          if (book.rating > 0)
                            Text(
                              '★' * book.rating + '☆' * (5 - book.rating),
                              style: const TextStyle(color: coral),
                            ),
                        ],
                      ),
                      if (book.line.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(book.line),
                        ),
                      if (book.quote.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 8),
                          padding: const EdgeInsets.only(left: 10),
                          decoration: const BoxDecoration(
                            border: Border(
                                left: BorderSide(color: coral, width: 3)),
                          ),
                          child: Text(
                            book.quote,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: scheme.outline,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                    ],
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

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final BookStatus status;

  @override
  Widget build(BuildContext context) {
    final reading = status == BookStatus.reading;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: reading
            ? coral
            : Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 12,
          color: reading ? Colors.white : null,
        ),
      ),
    );
  }
}
