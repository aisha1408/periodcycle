import 'package:uuid/uuid.dart';

/// Enum for different symptom types
enum SymptomType {
  cramps,
  bloating,
  headache,
  backache,
  mood,
  fatigue,
  acne,
  nausea,
  otherSymptom,
}

/// Extension to get readable symptom names
extension SymptomTypeExtension on SymptomType {
  String get displayName {
    const displayNames = {
      SymptomType.cramps: 'Cramps',
      SymptomType.bloating: 'Bloating',
      SymptomType.headache: 'Headache',
      SymptomType.backache: 'Backache',
      SymptomType.mood: 'Mood Changes',
      SymptomType.fatigue: 'Fatigue',
      SymptomType.acne: 'Acne',
      SymptomType.nausea: 'Nausea',
      SymptomType.otherSymptom: 'Other Symptom',
    };
    return displayNames[this] ?? 'Unknown';
  }

  String get emoji {
    // Returns emoji representation of symptom
    const emojis = {
      SymptomType.cramps: '🤕',
      SymptomType.bloating: '🤢',
      SymptomType.headache: '🤕',
      SymptomType.backache: '🔙',
      SymptomType.mood: '😢',
      SymptomType.fatigue: '😴',
      SymptomType.acne: '💧',
      SymptomType.nausea: '🤢',
      SymptomType.otherSymptom: '❓',
    };
    return emojis[this] ?? '❓';
  }
}

/// Enum for symptom severity
enum SymptomSeverity {
  mild,
  moderate,
  severe,
}

/// Model class for tracking symptoms on a specific day
class SymptomLog {
  final String id;
  final DateTime date;
  final List<SymptomType> symptoms;
  final Map<SymptomType, SymptomSeverity> severity;
  final String? mood;
  final int? moodIntensity; // 1-5 scale
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  SymptomLog({
    String? id,
    required this.date,
    List<SymptomType>? symptoms,
    Map<SymptomType, SymptomSeverity>? severity,
    this.mood,
    this.moodIntensity,
    this.notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        symptoms = symptoms ?? [],
        severity = severity ?? {},
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Creates a copy with optional field overrides
  SymptomLog copyWith({
    String? id,
    DateTime? date,
    List<SymptomType>? symptoms,
    Map<SymptomType, SymptomSeverity>? severity,
    String? mood,
    int? moodIntensity,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SymptomLog(
      id: id ?? this.id,
      date: date ?? this.date,
      symptoms: symptoms ?? this.symptoms,
      severity: severity ?? this.severity,
      mood: mood ?? this.mood,
      moodIntensity: moodIntensity ?? this.moodIntensity,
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
      'symptoms': symptoms.map((s) => s.name).toList(),
      'severity': severity.map((k, v) => MapEntry(k.name, v.name)),
      'mood': mood,
      'moodIntensity': moodIntensity,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Creates from JSON
  factory SymptomLog.fromJson(Map<String, dynamic> json) {
    final symptomsRaw = (json['symptoms'] as List<dynamic>?)?.cast<String>() ?? [];
    final severityRaw =
        (json['severity'] as Map<String, dynamic>?)?.map((k, v) {
          return MapEntry(
            SymptomType.values.byName(k),
            SymptomSeverity.values.byName(v as String),
          );
        }) ??
        {};

    return SymptomLog(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      symptoms: symptomsRaw
          .map((s) => SymptomType.values.byName(s))
          .toList(),
      severity: severityRaw,
      mood: json['mood'] as String?,
      moodIntensity: json['moodIntensity'] as int?,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  String toString() {
    return 'SymptomLog(id: $id, date: $date, symptoms: $symptoms, mood: $mood)';
  }
}
