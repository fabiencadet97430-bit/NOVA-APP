enum DayType { fast, normal, cheat }

extension DayTypeLabel on DayType {
  String get label {
    switch (this) {
      case DayType.fast:
        return "Fast";
      case DayType.normal:
        return "Normal";
      case DayType.cheat:
        return "Cheat";
    }
  }

  String get storageValue => name;

  static DayType fromStorage(String? value) {
    return DayType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => DayType.normal,
    );
  }
}

class DayPlan {
  const DayPlan({required this.day, required this.type});

  final String day;
  final DayType type;

  DayPlan copyWith({String? day, DayType? type}) {
    return DayPlan(day: day ?? this.day, type: type ?? this.type);
  }

  Map<String, dynamic> toJson() => {"day": day, "type": type.storageValue};

  factory DayPlan.fromJson(Map<String, dynamic> json) {
    return DayPlan(
      day: json["day"] as String? ?? "Monday",
      type: DayTypeLabel.fromStorage(json["type"] as String?),
    );
  }
}

class WeeklyPlan {
  WeeklyPlan({required this.weekStart, required this.days});

  final DateTime weekStart;
  final List<DayPlan> days;

  factory WeeklyPlan.defaultPlan() {
    return WeeklyPlan(
      weekStart: _startOfWeek(DateTime.now()),
      days: const [
        DayPlan(day: "Monday", type: DayType.normal),
        DayPlan(day: "Tuesday", type: DayType.normal),
        DayPlan(day: "Wednesday", type: DayType.normal),
        DayPlan(day: "Thursday", type: DayType.normal),
        DayPlan(day: "Friday", type: DayType.normal),
        DayPlan(day: "Saturday", type: DayType.cheat),
        DayPlan(day: "Sunday", type: DayType.normal),
      ],
    );
  }

  WeeklyPlan copyWith({DateTime? weekStart, List<DayPlan>? days}) {
    return WeeklyPlan(
      weekStart: weekStart ?? this.weekStart,
      days: days ?? this.days,
    );
  }

  Map<String, dynamic> toJson() => {
        "weekStart": weekStart.toIso8601String(),
        "days": days.map((day) => day.toJson()).toList(),
      };

  factory WeeklyPlan.fromJson(Map<String, dynamic> json) {
    final rawDays = json["days"];
    final days = rawDays is List
        ? rawDays
            .whereType<Map>()
            .map((day) => DayPlan.fromJson(Map<String, dynamic>.from(day)))
            .toList()
        : <DayPlan>[];

    return WeeklyPlan(
      weekStart: DateTime.tryParse(json["weekStart"] as String? ?? "") ??
          _startOfWeek(DateTime.now()),
      days: days.length == 7 ? days : WeeklyPlan.defaultPlan().days,
    );
  }

  static DateTime _startOfWeek(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    return normalized.subtract(Duration(days: normalized.weekday - 1));
  }
}