import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_settings.dart';
import '../models/cycle_entry.dart';
import '../services/prediction_service.dart';
import 'entry_editor_screen.dart';

class CalendarScreen extends StatefulWidget {
  final List<CycleEntry> entries;
  final AppSettings settings;
  final ValueChanged<CycleEntry> onSaveEntry;
  final ValueChanged<String> onDeleteEntry;

  const CalendarScreen({
    super.key,
    required this.entries,
    required this.settings,
    required this.onSaveEntry,
    required this.onDeleteEntry,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _year = now.year;
    _month = now.month;
  }

  void _shift(int delta) {
    setState(() {
      final next = DateTime(_year, _month + delta, 1);
      _year = next.year;
      _month = next.month;
    });
  }

  CycleEntry? _entryFor(DateTime day) {
    final found = widget.entries.where((e) {
      final end = e.end ?? e.start.add(Duration(days: widget.settings.periodLength - 1));
      return !day.isBefore(e.start) && !day.isAfter(end);
    });
    return found.isEmpty ? null : found.first;
  }

  Future<void> _openEditor(DateTime day, {CycleEntry? entry}) async {
    final result = await Navigator.of(context).push<CycleEntry>(
      MaterialPageRoute<CycleEntry>(
        builder: (_) => EntryEditorScreen(
          entry: entry,
          initialDate: day,
          onSave: widget.onSaveEntry,
          onDelete: entry == null ? null : (id) => widget.onDeleteEntry(id),
        ),
      ),
    );
    if (result != null) widget.onSaveEntry(result);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final prediction = PredictionService.predict(widget.entries, widget.settings);
    final first = DateTime(_year, _month, 1);
    final daysInMonth = DateTime(_year, _month + 1, 0).day;
    final leading = first.weekday - 1;
    final cells = <Widget>[];
    for (var i = 0; i < leading; i++) {
      cells.add(const SizedBox.shrink());
    }
    for (var d = 1; d <= daysInMonth; d++) {
      final day = DateTime(_year, _month, d);
      final entry = _entryFor(day);
      final predicted = !day.isBefore(prediction.windowStart) &&
          !day.isAfter(prediction.windowEnd);
      final isToday = day == DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
      cells.add(
        InkWell(
          onTap: () => _openEditor(day, entry: entry),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: entry != null
                  ? cs.primary
                  : (predicted ? cs.primaryContainer : Colors.transparent),
              borderRadius: BorderRadius.circular(12),
              border: isToday ? Border.all(color: cs.tertiary, width: 2) : null,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  '$d',
                  style: TextStyle(
                    color: entry != null ? cs.onPrimary : cs.onSurface,
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                if (entry != null && entry.symptoms.isNotEmpty)
                  Positioned(
                    bottom: 5,
                    child: CircleAvatar(radius: 2, backgroundColor: cs.onPrimary),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    final sorted = [...widget.entries]..sort((a, b) => b.start.compareTo(a.start));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(onPressed: () => _shift(-1), icon: const Icon(Icons.chevron_left)),
            Text(
              '${_year}年${_month}月',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            IconButton(onPressed: () => _shift(1), icon: const Icon(Icons.chevron_right)),
          ],
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          children: cells,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _legend(cs.primary, '经期'),
            const SizedBox(width: 16),
            _legend(cs.primaryContainer, '预测区间'),
            const SizedBox(width: 16),
            _legend(Colors.transparent, '普通日', border: true),
          ],
        ),
        const SizedBox(height: 24),
        Text('历史记录', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (sorted.isEmpty)
          Text('还没有记录', style: TextStyle(color: cs.onSurface.withOpacity(0.6))),
        ...sorted.map(
          (e) => Card(
            child: ListTile(
              title: Text(
                '${DateFormat('yyyy/M/d').format(e.start)}'
                '${e.end == null ? ' 起' : ' — ${DateFormat('M/d').format(e.end!)}'}',
              ),
              subtitle: Text([
                if (e.symptoms.isNotEmpty) e.symptoms.join('、'),
                if (e.mood.isNotEmpty) '心情：${e.mood}',
                e.note,
              ].where((s) => s.isNotEmpty).join(' · ')),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => widget.onDeleteEntry(e.id),
              ),
              onTap: () => _openEditor(e.start, entry: e),
            ),
          ),
        ),
      ],
    );
  }

  Widget _legend(Color color, String label, {bool border = false}) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: border ? Border.all(color: Colors.grey) : null,
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
