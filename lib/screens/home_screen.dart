import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_settings.dart';
import '../models/cycle_entry.dart';
import '../services/prediction_service.dart';
import 'entry_editor_screen.dart';

class HomeScreen extends StatelessWidget {
  final List<CycleEntry> entries;
  final AppSettings settings;
  final ValueChanged<CycleEntry> onSaveEntry;
  final VoidCallback onGoCalendar;

  const HomeScreen({
    super.key,
    required this.entries,
    required this.settings,
    required this.onSaveEntry,
    required this.onGoCalendar,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final prediction = PredictionService.predict(entries, settings);
    final days = prediction.center.difference(today).inDays;

    final todayMatches = entries.where((e) {
      final end = e.end ?? e.start.add(Duration(days: settings.periodLength - 1));
      return !today.isBefore(e.start) && !today.isAfter(end);
    }).toList();
    final todayEntry = todayMatches.isEmpty ? null : todayMatches.first;

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          children: [
            Text(
              '你好，今天感觉怎么样？',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Card(
              color: cs.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.auto_awesome, color: cs.onPrimaryContainer),
                        const SizedBox(width: 8),
                        Text(
                          '下次经期预测',
                          style: TextStyle(color: cs.onPrimaryContainer),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          days > 0 ? '$days' : '${days.abs()}',
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge
                              ?.copyWith(
                                color: cs.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          days > 0 ? '天后' : (days == 0 ? '就是今天' : '天前'),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: cs.onPrimaryContainer,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '可能区间：${DateFormat('M月d日').format(prediction.windowStart)} — '
                      '${DateFormat('M月d日').format(prediction.windowEnd)}',
                      style: TextStyle(color: cs.onPrimaryContainer),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: prediction.confidence / 100,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '可信度 ${prediction.confidence}%',
                          style: TextStyle(
                            color: cs.onPrimaryContainer,
                            fontSize: 12,
                          ),
                        ),
                      ],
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
                    Text('今日状态', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    if (todayEntry == null)
                      Text(
                        '今天还没有记录。如果经期来了，点下方按钮记一下。',
                        style: TextStyle(color: cs.onSurface.withOpacity(0.6)),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('经期第 ${today.difference(todayEntry.start).inDays + 1} 天'),
                          if (todayEntry.symptoms.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Wrap(
                                spacing: 6,
                                children: todayEntry.symptoms
                                    .map((s) => Chip(label: Text(s)))
                                    .toList(),
                              ),
                            ),
                          if (todayEntry.mood.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text('心情：${todayEntry.mood}'),
                            ),
                        ],
                      ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final entry = await Navigator.of(context).push<CycleEntry>(
                          MaterialPageRoute<CycleEntry>(
                            builder: (_) => EntryEditorScreen(
                              initialDate: today,
                              onSave: onSaveEntry,
                            ),
                          ),
                        );
                        if (entry != null) onSaveEntry(entry);
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text(todayEntry == null ? '记录今天' : '补充今日感受'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: Icon(Icons.calendar_month_outlined, color: cs.primary),
                title: const Text('查看日历与历史记录'),
                trailing: const Icon(Icons.chevron_right),
                onTap: onGoCalendar,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '本工具仅用于记录与参考，不构成医疗建议。',
              style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.5)),
            ),
          ],
        ),
        Positioned(
          right: 20,
          bottom: 20,
          child: FloatingActionButton(
            onPressed: () async {
              final entry = await Navigator.of(context).push<CycleEntry>(
                MaterialPageRoute<CycleEntry>(
                  builder: (_) => EntryEditorScreen(
                    initialDate: today,
                    onSave: onSaveEntry,
                  ),
                ),
              );
              if (entry != null) onSaveEntry(entry);
            },
            child: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }
}
