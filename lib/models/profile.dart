import '../core/app_dates.dart';

/// The goals and levels the database accepts, each with the text users see.
const Map<String, String> fitnessGoals = {
  'lose_weight': 'Lose weight',
  'build_muscle': 'Build muscle',
  'stay_fit': 'Stay fit',
};

const Map<String, String> fitnessLevels = {
  'beginner': 'Beginner',
  'intermediate': 'Intermediate',
  'advanced': 'Advanced',
};

/// The user's personal details: their row of the profiles table.
class Profile {
  const Profile({
    required this.id,
    required this.fullName,
    this.birthDate,
    this.heightCm,
    this.fitnessGoal,
    this.level,
    this.avatarUrl,
  });

  /// The same id as the Supabase Auth user.
  final String id;
  final String fullName;

  // Null until the user fills them in on Edit profile.
  final DateTime? birthDate;
  final int? heightCm;
  final String? fitnessGoal;
  final String? level;
  final String? avatarUrl;

  /// The first letter of the name, shown when there is no photo.
  String get initial {
    return fullName.isEmpty ? '?' : fullName[0].toUpperCase();
  }

  factory Profile.fromMap(Map<String, dynamic> map) {
    final birthDate = map['birth_date'] as String?;

    return Profile(
      id: map['id'] as String,
      fullName: map['full_name'] as String? ?? '',
      birthDate: birthDate == null ? null : DateTime.parse(birthDate),
      // Supabase can send 165 or 165.0, so read a num and convert it.
      heightCm: (map['height_cm'] as num?)?.round(),
      fitnessGoal: map['fitness_goal'] as String?,
      level: map['level'] as String?,
      avatarUrl: map['avatar_url'] as String?,
    );
  }

  /// The values to save. The id never changes, so it is left out.
  Map<String, dynamic> toMap() {
    return {
      'full_name': fullName,
      'birth_date': birthDate == null ? null : toDatabaseDate(birthDate!),
      'height_cm': heightCm,
      'fitness_goal': fitnessGoal,
      'level': level,
      'avatar_url': avatarUrl,
    };
  }
}
