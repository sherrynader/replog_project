import '../core/app_dates.dart';

/// One weight entry: a row of the weight_logs table.
class WeightLog {
  const WeightLog({
    this.id,
    this.userId,
    required this.weightKg,
    required this.logDate,
  });

  // The database creates these, so they are null before saving.
  final String? id;
  final String? userId;

  final double weightKg;
  final DateTime logDate;

  factory WeightLog.fromMap(Map<String, dynamic> map) {
    return WeightLog(
      id: map['id'] as String?,
      userId: map['user_id'] as String?,
      // Supabase can send 62 or 62.5, so read a num and convert it.
      weightKg: (map['weight_kg'] as num).toDouble(),
      logDate: DateTime.parse(map['log_date'] as String),
    );
  }

  /// The values to save. The database fills in id and user_id.
  Map<String, dynamic> toMap() {
    return {'weight_kg': weightKg, 'log_date': toDatabaseDate(logDate)};
  }
}
