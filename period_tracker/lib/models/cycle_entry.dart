class CycleEntry {
  final String id;
  final DateTime start;
  final DateTime? end;
  final List<String> symptoms;
  final String mood;
  final String note;
  final List<String> photos;

  CycleEntry({
    required this.id,
    required this.start,
    this.end,
    this.symptoms = const [],
    this.mood = '',
    this.note = '',
    this.photos = const [],
  });

  CycleEntry copyWith({
    String? id,
    DateTime? start,
    DateTime? end,
    bool clearEnd = false,
    List<String>? symptoms,
    String? mood,
    String? note,
    List<String>? photos,
  }) {
    return CycleEntry(
      id: id ?? this.id,
      start: start ?? this.start,
      end: clearEnd ? null : (end ?? this.end),
      symptoms: symptoms ?? this.symptoms,
      mood: mood ?? this.mood,
      note: note ?? this.note,
      photos: photos ?? this.photos,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'start': start.toIso8601String(),
        'end': end?.toIso8601String(),
        'symptoms': symptoms,
        'mood': mood,
        'note': note,
        'photos': photos,
      };

  factory CycleEntry.fromJson(Map<String, dynamic> json) {
    return CycleEntry(
      id: json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
      start: DateTime.parse(json['start'] as String),
      end: json['end'] == null ? null : DateTime.parse(json['end'] as String),
      symptoms: (json['symptoms'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      mood: json['mood'] as String? ?? '',
      note: json['note'] as String? ?? '',
      photos: (json['photos'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}
