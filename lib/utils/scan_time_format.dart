/// Human-readable relative time for scan history rows.
String formatScanWhen(DateTime createdAt) {
  final now = DateTime.now();
  final local = createdAt.toLocal();
  final today = DateTime(now.year, now.month, now.day);
  final scanDay = DateTime(local.year, local.month, local.day);
  final diff = now.difference(local);

  final time = _formatTime(local);

  if (diff.inMinutes < 2) return 'Just now';
  if (scanDay == today) return 'Today, $time';
  if (scanDay == today.subtract(const Duration(days: 1))) return 'Yesterday, $time';
  if (now.difference(scanDay).inDays < 7) return '${_weekday(local.weekday)}, $time';
  return '${local.month}/${local.day}/${local.year}';
}

String _formatTime(DateTime dt) {
  final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final m = dt.minute.toString().padLeft(2, '0');
  final ampm = dt.hour >= 12 ? 'PM' : 'AM';
  return '$h:$m $ampm';
}

String _weekday(int w) {
  const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return names[w - 1];
}
