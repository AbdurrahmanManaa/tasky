import 'dart:math';

String formatFileSize(int? bytes) {
  if (bytes == null || bytes <= 0) return '0 B';
  const suffixes = ['B', 'KB', 'MB', 'GB'];
  var i = (log(bytes) / log(1024)).floor();
  i = i.clamp(0, suffixes.length - 1);
  return '${(bytes / pow(1024, i)).toStringAsFixed(1)} ${suffixes[i]}';
}
