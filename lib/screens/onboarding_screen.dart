import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_settings.dart';

class OnboardingScreen extends StatefulWidget {
  final ValueChanged<AppSettings> onDone;

  const OnboardingScreen({super.key, required this.onDone});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  DateTime _date = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  final _cycleController = TextEditingController(text: '28');
  final _periodController = TextEditingController(text: '5');

  @override
  void dispose() {
    _cycleController.dispose();
    _periodController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _finish() {
    final cycle = int.tryParse(_cycleController.text) ?? 28;
    final period = int.tryParse(_periodController.text) ?? 5;
    widget.onDone(AppSettings(
      lastStart: _date,
      cycleLength: cycle.clamp(15, 60),
      periodLength: period.clamp(1, 14),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                Icon(Icons.favorite_outline, size: 64, color: cs.primary),
                const SizedBox(height: 16),
                Text(
                  '开始记录你的周期',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '只需一分钟，之后随时可以修改。数据只保存在这台设备上。',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: cs.onSurface.withOpacity(0.6)),
                ),
                const SizedBox(height: 32),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.event, color: cs.primary),
                          title: const Text('上次经期开始日'),
                          subtitle: Text(DateFormat('yyyy年M月d日').format(_date)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _pickDate,
                        ),
                        const Divider(),
                        TextField(
                          controller: _cycleController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: '平均周期长度（天）',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _periodController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: '经期通常持续（天）',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _finish,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('开始使用'),
                ),
                const SizedBox(height: 16),
                Text(
                  '本工具仅用于记录与参考，不构成医疗建议。',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: cs.onSurface.withOpacity(0.5)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
