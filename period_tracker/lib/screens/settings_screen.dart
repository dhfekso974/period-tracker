import 'package:flutter/material.dart';

import '../models/app_settings.dart';
import '../models/cycle_entry.dart';
import '../services/notification_service.dart';
import '../widgets/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  final AppSettings settings;
  final List<CycleEntry> entries;
  final ValueChanged<AppSettings> onUpdateSettings;
  final Future<String> Function() onExport;
  final ValueChanged<String> onDeleteEntry;

  const SettingsScreen({
    super.key,
    required this.settings,
    required this.entries,
    required this.onUpdateSettings,
    required this.onExport,
    required this.onDeleteEntry,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        Text('设置', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('视觉风格', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: List.generate(AppTheme.themeNames.length + 1, (i) {
                    final label = i < AppTheme.themeNames.length ? AppTheme.themeNames[i] : '自定义';
                    return ChoiceChip(
                      label: Text(label),
                      selected: settings.themeIndex == i,
                      onSelected: (_) => onUpdateSettings(settings.copyWith(themeIndex: i)),
                    );
                  }),
                ),
                if (settings.themeIndex >= AppTheme.themeNames.length)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: TextField(
                      decoration: const InputDecoration(
                        labelText: '主题色 HEX（例如 8E7CC3）',
                        border: OutlineInputBorder(),
                      ),
                      controller: TextEditingController(text: settings.customColor),
                      onSubmitted: (v) => onUpdateSettings(settings.copyWith(customColor: v)),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                secondary: Icon(Icons.notifications_outlined, color: cs.primary),
                title: const Text('经期提醒'),
                subtitle: const Text('提前通知，通知内容不显示敏感词'),
                value: settings.notificationEnabled,
                onChanged: (v) async {
                  if (v) {
                    final granted = await NotificationService.requestPermission();
                    if (!granted && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('未获得通知权限，请在系统设置中开启')),
                      );
                      return;
                    }
                  }
                  onUpdateSettings(settings.copyWith(notificationEnabled: v));
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.event_note_outlined, color: cs.primary),
                title: const Text('提前几天提醒'),
                trailing: DropdownButton<int>(
                  value: settings.reminderDays,
                  items: [1, 2, 3, 5, 7]
                      .map((d) => DropdownMenuItem(value: d, child: Text('$d 天')))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) onUpdateSettings(settings.copyWith(reminderDays: v));
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.backup_outlined, color: cs.primary),
                title: const Text('导出 JSON 备份'),
                subtitle: const Text('包含全部记录与设置'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  try {
                    final path = await onExport();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('已导出：$path')),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('导出失败：$e')),
                      );
                    }
                  }
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.delete_sweep_outlined, color: cs.primary),
                title: const Text('清空全部记录'),
                subtitle: Text('当前共 ${entries.length} 条记录'),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('确认清空？'),
                      content: const Text('这会删除所有经期记录，建议先导出备份。'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
                        FilledButton(
                          onPressed: () {
                            for (final e in entries) {
                              onDeleteEntry(e.id);
                            }
                            Navigator.pop(ctx);
                          },
                          child: const Text('清空'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          '数据只保存在本机，不会上传。\n本工具仅用于记录与参考，不构成医疗建议。',
          style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.5)),
        ),
      ],
    );
  }
}
