class Formatter {
  static String formatCount(int count) {
    if (count < 1000) return count.toString();
    if (count < 1000000) {
      final double k = count / 1000;
      return '${k.toStringAsFixed(k.truncateToDouble() == k ? 0 : 1)}k';
    }
    final double m = count / 1000000;
    return '${m.toStringAsFixed(m.truncateToDouble() == m ? 0 : 1)}m';
  }
}
