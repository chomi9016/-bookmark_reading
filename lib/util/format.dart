String _two(int n) => n.toString().padLeft(2, '0');

String formatDate(DateTime? d) {
  if (d == null) return '';
  return '${d.year}.${_two(d.month)}.${_two(d.day)}';
}

String formatPeriod(DateTime? start, DateTime? end) {
  if (start == null && end == null) return '';
  if (start != null && end != null) {
    return '${formatDate(start)} ~ ${formatDate(end)}';
  }
  if (start != null) return '${formatDate(start)} ~';
  return '~ ${formatDate(end)}';
}
