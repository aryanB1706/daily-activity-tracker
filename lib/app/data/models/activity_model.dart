import 'package:cloud_firestore/cloud_firestore.dart';

class ActivityModel {
  const ActivityModel({
    required this.id,
    required this.date,
    required this.steps,
    required this.foodIntake,
    required this.waterConsumption,
  });

  final String id;
  final DateTime date;
  final int steps;
  final String foodIntake;
  final double waterConsumption;

  factory ActivityModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return ActivityModel(
      id: id ?? map['id'] as String? ?? '',
      date: _parseDate(map['date']),
      steps: (map['steps'] as num?)?.toInt() ?? 0,
      foodIntake: map['foodIntake'] as String? ?? '',
      waterConsumption: (map['waterConsumption'] as num?)?.toDouble() ?? 0,
    );
  }

  factory ActivityModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    return ActivityModel.fromMap(
      document.data() ?? <String, dynamic>{},
      id: document.id,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'date': Timestamp.fromDate(date),
      'steps': steps,
      'foodIntake': foodIntake,
      'waterConsumption': waterConsumption,
    };
  }

  ActivityModel copyWith({
    String? id,
    DateTime? date,
    int? steps,
    String? foodIntake,
    double? waterConsumption,
  }) {
    return ActivityModel(
      id: id ?? this.id,
      date: date ?? this.date,
      steps: steps ?? this.steps,
      foodIntake: foodIntake ?? this.foodIntake,
      waterConsumption: waterConsumption ?? this.waterConsumption,
    );
  }

  static DateTime _parseDate(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }

    return DateTime.now();
  }
}
