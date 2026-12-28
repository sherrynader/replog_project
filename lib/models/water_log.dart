import '../core/app_dates.dart';

/// One drink of water: a row of the water_logs table.
class WaterLog {
  const WaterLog({
    this.id,
    this.userId,
    required this.amountMl,
    required this.logDate,
  });

  // The database creates these, so they are null before saving.
  final String? id;
  final String? userId;

  final int amountMl;
  final DateTime logDate;

  factory WaterLog.fromMap(Map<String, dynamic> map) {
    return WaterLog(
      id: map['id'] as String?,
      userId: map['user_id'] as String?,
      amountMl: map['amount_ml'] as int,
      logDate: DateTime.parse(map['log_date'] as String),
    );
  }

  /// The values to save. The database fills in id and user_id.
  Map<String, dynamic> toMap() {
    return {'amount_ml': amountMl, 'log_date': toDatabaseDate(logDate)};
  }
}
