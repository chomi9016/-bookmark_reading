import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../state/library_store.dart';
import '../theme.dart';

/// 독서 기록 통계 (연도별 완독 수, 월별 막대)
class StatsTab extends StatefulWidget {
  const StatsTab({super.key});

  @override
  State<StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<StatsTab> {
  int _year = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LibraryStore>();
    final text = Theme.of(context).textTheme;

    final finished = store.byStatus(ReadingStatus.finished);
    final inYear = finished
        .where((b) => (b.endDate ?? b.createdAt).year == _year)
        .toList();
    final monthly = List<int>.filled(12, 0);
    for (final b in inYear) {
      monthly[(b.endDate ?? b.createdAt).month - 1]++;
    }
    final rated = inYear.where((b) => b.rating > 0).toList();
    final avg = rated.isEmpty
        ? 0.0
        : rated.map((b) => b.rating).reduce((a, b) => a + b) / rated.length;
    final pages = inYear.fold<int>(0, (s, b) => s + b.totalPages);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text('기록',
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        Row(
          children: [
            IconButton(
              onPressed: () => setState(() => _year--),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text('$_year년',
                  textAlign: TextAlign.center,
                  style:
                      text.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            ),
            IconButton(
              onPressed: _year >= DateTime.now().year
                  ? null
                  : () => setState(() => _year++),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.7,
          children: [
            _Stat(label: '다 읽은 책', value: '${inYear.length}', unit: '권'),
            _Stat(
                label: '평균 별점',
                value: rated.isEmpty ? '-' : avg.toStringAsFixed(1),
                unit: rated.isEmpty ? '' : '점'),
            _Stat(label: '읽은 쪽수', value: '$pages', unit: '쪽'),
            _Stat(
                label: '읽는 중',
                value: '${store.countOf(ReadingStatus.reading)}',
                unit: '권'),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('월별 완독', style: text.titleSmall),
                const SizedBox(height: 16),
                _MonthlyBars(values: monthly),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading:
                const Icon(Icons.format_quote_rounded, color: AppColors.ribbon),
            title: const Text('지금까지 모은 문장'),
            trailing: Text('${store.quoteCount}개',
                style: text.titleMedium?.copyWith(color: AppColors.green)),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            leading:
                const Icon(Icons.library_books_outlined, color: AppColors.green),
            title: const Text('전체 완독'),
            trailing: Text('${finished.length}권',
                style: text.titleMedium?.copyWith(color: AppColors.green)),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  const _Stat({required this.label, required this.value, required this.unit});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: text.bodySmall?.copyWith(color: AppColors.inkSoft)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(
                  child: Text(value,
                      overflow: TextOverflow.ellipsis,
                      style: text.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 3),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(unit,
                      style:
                          text.bodySmall?.copyWith(color: AppColors.inkSoft)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthlyBars extends StatelessWidget {
  final List<int> values;
  const _MonthlyBars({required this.values});

  @override
  Widget build(BuildContext context) {
    final maxV = values.fold<int>(0, (m, v) => v > m ? v : m);
    const barMax = 110.0;
    final small = Theme.of(context)
        .textTheme
        .labelSmall
        ?.copyWith(color: AppColors.inkSoft);
    return SizedBox(
      height: barMax + 40,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(12, (i) {
          final v = values[i];
          final h = maxV == 0 ? 0.0 : barMax * v / maxV;
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (v > 0) Text('$v', style: small),
                const SizedBox(height: 2),
                Container(
                  height: v == 0 ? 3 : h,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: v == 0 ? AppColors.line : AppColors.green,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 6),
                Text('${i + 1}', style: small),
              ],
            ),
          );
        }),
      ),
    );
  }
}
