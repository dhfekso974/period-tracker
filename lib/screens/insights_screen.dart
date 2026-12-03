import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_settings.dart';
import '../models/cycle_entry.dart';
import '../services/prediction_service.dart';

class InsightsScreen extends StatelessWidget {
  final List<CycleEntry> entries;
  final AppSettings settings;

  const InsightsScreen({super.key, required this.entries, required this.settings});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final starts = entries.map((e) => e.start).toList()..sort();
    final lengths = <int>[];
    for (var i = 1; i < starts.length; i++) {
      lengths.add(starts[i].difference(starts[i - 1]).inDays);
    }
    final recent = lengths.length > 8 ? lengths.sublist(lengths.length - 8) : lengths;
    final periodAvg = PredictionService.averagePeriodLength(entries, settings);

    final byMonth = <String, List<int>>{};
    for (var i = 1; i < starts.length; i++) {
      final key = DateFormat('yyyy-MM').format(starts[i]);
      byMonth.putIfAbsent(key, () => []).add(starts[i].difference(starts[i - 1]).inDays);
    }
    final monthly = byMonth.entries.toList()..sort((a, b) => a.key.compareTo(b.key));

    final symptomCounts = <String, int>{};
    for (final e in entries) {
      for (final s in e.symptoms) {
        symptomCounts[s] = (symptomCounts[s] ?? 0) + 1;
      }
    }
    final sortedSymptoms = symptomCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        Text('身体洞察', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _statCard(context, '平均周期', '${lengths.isEmpty ? settings.cycleLength : (lengths.reduce((a, b) => a + b) / lengths.length).round()} 天')),
            const SizedBox(width: 12),
            Expanded(child: _statCard(context, '平均经期', '$periodAvg 天')),
          ],
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('周期长度趋势', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('纵向看最近几次周期的变化', style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.6))),
                const SizedBox(height: 20),
                if (recent.isEmpty)
                  Text('至少记录两次经期后显示', style: TextStyle(color: cs.onSurface.withOpacity(0.6)))
                else
                  SizedBox(
                    height: 150,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: recent.map((v) {
                        final maxV = recent.reduce((a, b) => a > b ? a : b);
                        final h = 20 + (v / maxV) * 110;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text('$v', style: const TextStyle(fontSize: 11)),
                                const SizedBox(height: 4),
                                Container(
                                  height: h,
                                  decoration: BoxDecoration(
                                    color: cs.primary.withOpacity(0.75),
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('月度对比', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text('横向比较各月份的平均周期', style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.6))),
                const SizedBox(height: 16),
                if (monthly.isEmpty)
                  Text('暂无数据', style: TextStyle(color: cs.onSurface.withOpacity(0.6)))
                else
                  ...monthly.map((m) {
                    final avg = m.value.reduce((a, b) => a + b) / m.value.length;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          SizedBox(width: 62, child: Text(m.key, style: const TextStyle(fontSize: 12))),
                          Expanded(
                            child: LinearProgressIndicator(
                              value: (avg / 60).clamp(0.0, 1.0).toDouble(),
                              minHeight: 10,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(width: 34, child: Text('${avg.round()}天', style: const TextStyle(fontSize: 12))),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('症状频次', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                if (sortedSymptoms.isEmpty)
                  Text('还没有记录症状', style: TextStyle(color: cs.onSurface.withOpacity(0.6)))
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: sortedSymptoms
                        .map((s) => Chip(label: Text('${s.key} ×${s.value}')))
                        .toList(),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _statCard(BuildContext context, String label, String value) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.6))),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
