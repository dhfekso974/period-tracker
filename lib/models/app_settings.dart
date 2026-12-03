class AppSettings {
  DateTime? lastStart;
  int cycleLength;
  int periodLength;
  int reminderDays;
  int themeIndex;
  String customColor;
  bool notificationEnabled;

  AppSettings({
    this.lastStart,
    this.cycleLength = 28,
    this.periodLength = 5,
    this.reminderDays = 3,
    this.themeIndex = 0,
    this.customColor = 'FF8E7CC3',
    this.notificationEnabled = false,
  });

  AppSettings copyWith({
    DateTime? lastStart,
    int? cycleLength,
    int? periodLength,
    int? reminderDays,
    int? themeIndex,
    String? customColor,
    bool? notificationEnabled,
  }) {
    return AppSettings(
      lastStart: lastStart ?? this.lastStart,
      cycleLength: cycleLength ?? this.cycleLength,
      periodLength: periodLength ?? this.periodLength,
      reminderDays: reminderDays ?? this.reminderDays,
      themeIndex: themeIndex ?? this.themeIndex,
      customColor: customColor ?? this.customColor,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'lastStart': lastStart?.toIso8601String(),
        'cycleLength': cycleLength,
        'periodLength': periodLength,
        'reminderDays': reminderDays,
        'themeIndex': themeIndex,
        'customColor': customColor,
        'notificationEnabled': notificationEnabled,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      lastStart: json['lastStart'] == null
          ? null
          : DateTime.parse(json['lastStart'] as String),
      cycleLength: json['cycleLength'] as int? ?? 28,
      periodLength: json['periodLength'] as int? ?? 5,
      reminderDays: json['reminderDays'] as int? ?? 3,
      themeIndex: json['themeIndex'] as int? ?? 0,
      customColor: json['customColor'] as String? ?? 'FF8E7CC3',
      notificationEnabled: json['notificationEnabled'] as bool? ?? false,
    );
  }
}
