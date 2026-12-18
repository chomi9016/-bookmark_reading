import 'package:flutter/material.dart';

import '../models/book.dart';
import '../theme.dart';
import '../util/format.dart';
import 'book_spine.dart';
import 'star_rating.dart';

class BookTile extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;
  final bool showStatus;

  const BookTile({
    super.key,
    required this.book,
    required this.onTap,
    this.showStatus = false,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BookSpine(title: book.title),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            book.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (showStatus)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Text(
                              book.status.label,
                              style: text.labelSmall
                                  ?.copyWith(color: AppColors.green),
                            ),
                          ),
                      ],
                    ),
                    if (book.author.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        book.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            text.bodySmall?.copyWith(color: AppColors.inkSoft),
                      ),
                    ],
                    const SizedBox(height: 10),
                    _bottom(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottom(BuildContext context) {
    final small = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(color: AppColors.inkSoft);
    switch (book.status) {
      case ReadingStatus.reading:
        if (book.totalPages <= 0) {
          return Text('${formatDate(book.startDate)} 시작', style: small);
        }
        return Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: book.progress,
                  minHeight: 5,
                  backgroundColor: AppColors.line,
                  color: AppColors.green,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text('${(book.progress * 100).round()}%', style: small),
          ],
        );
      case ReadingStatus.finished:
        return Row(
          children: [
            StarRating(rating: book.rating, size: 15),
            const Spacer(),
            Text(formatDate(book.endDate), style: small),
          ],
        );
      case ReadingStatus.wish:
        return Text('${formatDate(book.createdAt)} 담음', style: small);
    }
  }
}
