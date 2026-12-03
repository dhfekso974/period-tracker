import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../models/cycle_entry.dart';

const List<String> kSymptoms = [
  '头痛',
  '胸胀',
  '腰酸',
  '长痘',
  '腹胀',
  '疲劳',
  '食欲增加',
  '失眠',
];

const List<String> kMoods = ['平静', '开心', '烦躁', '低落', '焦虑', '敏感'];

class EntryEditorScreen extends StatefulWidget {
  final CycleEntry? entry;
  final DateTime initialDate;
  final ValueChanged<CycleEntry> onSave;
  final ValueChanged<String>? onDelete;

  const EntryEditorScreen({
    super.key,
    this.entry,
    required this.initialDate,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<EntryEditorScreen> createState() => _EntryEditorScreenState();
}

class _EntryEditorScreenState extends State<EntryEditorScreen> {
  late DateTime _start;
  DateTime? _end;
  late List<String> _symptoms;
  String _mood = '';
  final _noteController = TextEditingController();
  final List<String> _photos = [];

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    _start = e?.start ?? widget.initialDate;
    _end = e?.end;
    _symptoms = e == null ? <String>[] : [...e.symptoms];
    _mood = e?.mood ?? '';
    _noteController.text = e?.note ?? '';
    if (e != null) _photos.addAll(e.photos);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _start : (_end ?? _start),
      firstDate: DateTime(2000),
      lastDate: DateTime(DateTime.now().year + 1),
    );
    if (picked == null) return;
    final day = DateTime(picked.year, picked.month, picked.day);
    setState(() {
      if (isStart) {
        _start = day;
        if (_end != null && _end!.isBefore(_start)) _end = null;
      } else {
        _end = day;
      }
    });
  }

  Future<void> _addPhoto() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 80,
    );
    if (xFile == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final photosDir = Directory('${dir.path}/photos');
    if (!photosDir.existsSync()) photosDir.createSync(recursive: true);
    final name = 'photo_${DateTime.now().microsecondsSinceEpoch}.jpg';
    final target = File('${photosDir.path}/$name');
    await File(xFile.path).copy(target.path);
    setState(() => _photos.add(target.path));
  }

  void _save() {
    final entry = CycleEntry(
      id: widget.entry?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      start: _start,
      end: _end,
      symptoms: _symptoms,
      mood: _mood,
      note: _noteController.text.trim(),
      photos: _photos,
    );
    widget.onSave(entry);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entry == null ? '记录经期' : '编辑记录'),
        actions: [
          if (widget.entry != null && widget.onDelete != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                widget.onDelete!(widget.entry!.id);
                Navigator.of(context).pop();
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.play_arrow, color: cs.primary),
                    title: const Text('开始日期'),
                    trailing: Text('${_start.month}月${_start.day}日'),
                    onTap: () => _pickDate(isStart: true),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.stop, color: cs.primary),
                    title: const Text('结束日期'),
                    trailing: Text(
                      _end == null ? '未结束' : '${_end!.month}月${_end!.day}日',
                    ),
                    onTap: () => _pickDate(isStart: false),
                  ),
                  if (_end != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => setState(() => _end = null),
                        child: const Text('清除结束日'),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('身体感受', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kSymptoms.map((s) {
                final selected = _symptoms.contains(s);
                return FilterChip(
                  label: Text(s),
                  selected: selected,
                  onSelected: (v) => setState(() {
                    if (v) {
                      _symptoms.add(s);
                    } else {
                      _symptoms.remove(s);
                    }
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('心情', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kMoods.map((m) {
                return ChoiceChip(
                  label: Text(m),
                  selected: _mood == m,
                  onSelected: (v) => setState(() => _mood = v ? m : ''),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _noteController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: '备注（选填）',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _addPhoto,
                  icon: const Icon(Icons.photo_outlined),
                  label: const Text('添加照片'),
                ),
                const SizedBox(width: 12),
                Text('${_photos.length} 张', style: TextStyle(color: cs.onSurface.withOpacity(0.6))),
              ],
            ),
            if (_photos.isNotEmpty)
              SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _photos.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) => Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(_photos[i]),
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: InkWell(
                          onTap: () => setState(() => _photos.removeAt(i)),
                          child: const CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.black54,
                            child: Icon(Icons.close, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }
}
