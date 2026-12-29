/// The six muscle groups the database accepts, in the order the app shows them.
const muscleGroups = ['chest', 'back', 'legs', 'shoulders', 'arms', 'core'];

/// Turns a saved value such as chest into the text on screen, Chest.
String muscleGroupLabel(String muscleGroup) {
  if (muscleGroup.isEmpty) return '';
  return muscleGroup[0].toUpperCase() + muscleGroup.substring(1);
}

/// The endings of a link to one picture.
const pictureEndings = ['.jpg', '.jpeg', '.png', '.webp', '.gif'];

/// True for a link to one picture, false for a folder with 0.jpg and 1.jpg.
bool isPictureLink(String url) {
  final path = Uri.tryParse(url)?.path.toLowerCase() ?? '';
  return pictureEndings.any(path.endsWith);
}

/// One exercise in the library: a row of the exercises table.
class Exercise {
  const Exercise({
    this.id,
    this.userId,
    required this.name,
    required this.muscleGroup,
    this.equipment = '',
    this.instructions = '',
    this.videoUrl,
    this.imageUrl,
    this.description = '',
    this.difficulty,
    this.isArchived = false,
  });

  // The database creates the id, so it is null before saving.
  final String? id;

  // The owner. It is null for a starter exercise, which everyone can see.
  final String? userId;

  final String name;
  final String muscleGroup;

  // Optional, so these are empty when the user leaves them out.
  final String equipment;
  final String instructions;

  // The demonstration video. Null when the exercise has none.
  final String? videoUrl;

  // The folder with the photos 0.jpg (start) and 1.jpg (finish), or a link to
  // one picture that an admin added. Null when there are no photos.
  final String? imageUrl;

  // Only shared exercises have these, and only admins can change them.
  final String description;
  final String? difficulty; // beginner, intermediate or advanced

  /// True when an admin removed it from the library. Old workouts still use it.
  final bool isArchived;

  /// The link to the first photo, or null.
  String? get photoUrl {
    final url = imageUrl;
    if (url == null) return null;
    return isPictureLink(url) ? url : '$url/0.jpg';
  }

  /// True when a user added this exercise, so it can be edited or deleted.
  /// The security rules never send another user's exercises to the app.
  bool get isMine => userId != null;

  /// Builds an exercise from a row that came from Supabase.
  factory Exercise.fromMap(Map<String, dynamic> map) {
    return Exercise(
      id: map['id'] as String,
      userId: map['user_id'] as String?,
      name: map['name'] as String,
      muscleGroup: map['muscle_group'] as String,
      // These columns can be empty in the database.
      equipment: map['equipment'] as String? ?? '',
      instructions: map['instructions'] as String? ?? '',
      videoUrl: map['video_url'] as String?,
      imageUrl: map['image_url'] as String?,
      description: map['description'] as String? ?? '',
      difficulty: map['difficulty'] as String?,
      isArchived: map['is_archived'] as bool? ?? false,
    );
  }

  /// The values to save. The database fills in id and user_id itself.
  /// The two links are left out, because users cannot change them in the app.
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'muscle_group': muscleGroup,
      'equipment': equipment,
      'instructions': instructions,
    };
  }

  /// Every value an admin can save. Without an owner, everyone can see it.
  Map<String, dynamic> toSharedMap() {
    return {
      ...toMap(),
      'user_id': null,
      'video_url': videoUrl,
      'image_url': imageUrl,
      'description': description,
      'difficulty': difficulty,
    };
  }
}
