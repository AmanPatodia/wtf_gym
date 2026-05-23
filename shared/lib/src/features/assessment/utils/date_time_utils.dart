DateTime nextSlot() {
  final now = DateTime.now().add(const Duration(minutes: 30));
  final minute = now.minute < 30 ? 30 : 60;
  return DateTime(
    now.year,
    now.month,
    now.day,
    now.hour,
    minute == 60 ? 0 : 30,
  ).add(Duration(hours: minute == 60 ? 1 : 0));
}

List<DateTime> nextSlots() {
  final start = nextSlot();
  return List.generate(
    3 * 8,
    (index) => start.add(Duration(minutes: index * 30)),
  ).where((slot) => slot.difference(start).inDays < 3).toList();
}

String formatDateTime(DateTime value) {
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');
  return '${value.month}/${value.day} $hour:$minute';
}

String relativeTime(DateTime value) {
  final diff = DateTime.now().difference(value);
  if (diff.inMinutes < 1) {
    return 'now';
  }
  if (diff.inHours < 1) {
    return '${diff.inMinutes}m';
  }
  if (diff.inDays < 1) {
    return '${diff.inHours}h';
  }
  return '${diff.inDays}d';
}
