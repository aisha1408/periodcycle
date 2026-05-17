import 'package:uuid/uuid.dart';

/// Represents the intensity level of menstrual flow
enum FlowIntensity {
  light,
  medium,
  heavy,
}

/// Model class for a cycle entry (period day log)
class CycleEntry {
  final String id;
  final DateTime date;
  final FlowIntensity? flowIntensity;
  final bool isPeriodDay;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  CycleEntry({
    String? id,
    required this.date,
    this.flowIntensity,
    required this.isPeriodDay,
    this.notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Creates a copy of this cycle entry with optional field overrides
  CycleEntry copyWith({
    String? id,
    DateTime? date,
    FlowIntensity? flowIntensity,
    bool? isPeriodDay,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CycleEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      flowIntensity: flowIntensity ?? this.flowIntensity,
      isPeriodDay: isPeriodDay ?? this.isPeriodDay,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Converts to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'flowIntensity': flowIntensity?.name,
      'isPeriodDay': isPeriodDay,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Creates from JSON
  factory CycleEntry.fromJson(Map<String, dynamic> json) {
    return CycleEntry(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      flowIntensity: json['flowIntensity'] != null
          ? FlowIntensity.values.byName(json['flowIntensity'] as String)
          : null,
      isPeriodDay: json['isPeriodDay'] as bool,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  String toString() {
    return 'CycleEntry(id: $id, date: $date, flowIntensity: $flowIntensity, isPeriodDay: $isPeriodDay)';
  }
}
