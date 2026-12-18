class PulseStats {
  const PulseStats({
    required this.count,
    required this.min,
    required this.max,
    required this.average,
    required this.from,
    required this.to,
  });
  final int count, min, max;
  final double average;
  final DateTime from, to;
}
