import 'dart:math';

import '../models/app_settings.dart';
import '../models/cycle_entry.dart';

class Prediction {
  final DateTime center;
  final DateTime windowStart;
  final DateTime windowEnd;
  final int confidence;
  final int avgCycle;

  Prediction({
    required this.center,
    required this.windowStart,
    required this.windowEnd,
    required this.confidence,
    required this.avgCycle,
  });
}

class PredictionService {
  /// 去异常 + 近期加权：周期长度越近权重越高，偏离中位数过多的周期被剔除。
  static Prediction predict(List<CycleEntry> entries, AppSettings settings) {
    final starts = entries.map((e) => e.start).toList()..sort();
    final last = starts.isNotEmpty
        ? starts.last
        : (settings.lastStart ?? DateTime.now());

    final lengths = <int>[];
    for (var i = 1; i < starts.length; i++) {
      final d = starts[i].difference(starts[i - 1]).inDays;
      if (d >= 15 && d <= 60) lengths.add(d);
    }
    if (lengths.isEmpty) lengths.add(settings.cycleLength.clamp(15, 60).toInt());

    final median = _median(lengths);
    final kept = lengths
        .where((v) => (v - median).abs() <= max(7, median * 0.25))
        .toList();
    if (kept.isEmpty) kept.addAll(lengths);

    var weightedSum = 0.0;
    var weightSum = 0.0;
    for (var i = 0; i < kept.length; i++) {
      final w = (i + 1).toDouble();
      weightedSum += kept[i] * w;
      weightSum += w;
    }
    final avg = weightedSum / weightSum;

    final mean = kept.reduce((a, b) => a + b) / kept.length;
    final variance =
        kept.fold<double>(0, (sum, v) => sum + pow(v - mean, 2).toDouble()) /
        kept.length;
    final sd = sqrt(variance);

    final halfWidth = min(10, max(2, sd.round() + 1)).toInt();
    var confidence = 96 - (sd.round() * 3) - (kept.length < 2 ? 10 : 0);
    if (lengths.length < 3) confidence -= 18;
    confidence = confidence.clamp(30, 98).toInt();

    final center = DateTime(last.year, last.month, last.day)
        .add(Duration(days: avg.round()));
    return Prediction(
      center: center,
      windowStart: center.subtract(Duration(days: halfWidth)),
      windowEnd: center.add(Duration(days: halfWidth)),
      confidence: confidence,
      avgCycle: avg.round(),
    );
  }

  static double _median(List<int> values) {
    final sorted = [...values]..sort();
    final mid = sorted.length ~/ 2;
    if (sorted.length.isOdd) return sorted[mid].toDouble();
    return (sorted[mid - 1] + sorted[mid]) / 2.0;
  }

  static int averagePeriodLength(List<CycleEntry> entries, AppSettings settings) {
    final lengths = entries
        .where((e) => e.end != null)
        .map((e) => e.end!.difference(e.start).inDays + 1)
        .where((d) => d >= 1 && d <= 14)
        .toList();
    if (lengths.isEmpty) return settings.periodLength;
    return (lengths.reduce((a, b) => a + b) / lengths.length).round();
  }
}
