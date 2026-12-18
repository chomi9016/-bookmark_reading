import 'package:flutter/material.dart';

import '../theme.dart';

/// 별점 0~5. onChanged가 있으면 탭해서 바꿀 수 있고,
/// 같은 별을 다시 누르면 0점이 된다.
class StarRating extends StatelessWidget {
  final int rating;
  final ValueChanged<int>? onChanged;
  final double size;

  const StarRating({
    super.key,
    required this.rating,
    this.onChanged,
    this.size = 18,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < rating;
        final icon = Icon(
          filled ? Icons.star_rounded : Icons.star_outline_rounded,
          size: size,
          color: filled ? AppColors.star : AppColors.line,
        );
        final cb = onChanged;
        if (cb == null) return icon;
        return InkResponse(
          radius: size,
          onTap: () => cb(rating == i + 1 ? 0 : i + 1),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: icon,
          ),
        );
      }),
    );
  }
}
