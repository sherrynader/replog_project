// Checks for the admin's exercise form. Each one returns the message to show,
// or null when the text is fine.
import '../models/exercise.dart';

/// The endings of the videos the app can play.
const videoEndings = ['.mp4', '.webm', '.mov'];

/// The name is needed, and [others] may not have the same one.
String? checkExerciseName(String? text, List<Exercise> others) {
  final name = (text ?? '').trim();
  if (name.isEmpty) return 'Enter a name.';
  if (name.length > 40) return 'Use 40 characters or fewer.';

  for (final other in others) {
    if (other.name.trim().toLowerCase() != name.toLowerCase()) continue;
    return other.isArchived
        ? 'An archived exercise has this name. Restore it instead.'
        : 'This exercise already exists.';
  }
  return null;
}

/// Users follow these steps, so there must be at least one real sentence.
String? checkInstructions(String? text) {
  final steps = (text ?? '').trim();
  if (steps.isEmpty) return 'Write at least one step.';
  if (steps.length < 10) return 'Explain the step in a full sentence.';
  if (steps.length > 1500) return 'Use 1500 characters or fewer.';
  return null;
}

/// Optional. A link that was [saved] before is always fine, because the
/// starter exercises use a folder of photos instead of one picture.
String? checkPictureLink(String? text, {String? saved}) {
  final link = (text ?? '').trim();
  if (link.isEmpty || link == saved) return null;
  if (!_isSafeLink(link)) return 'The link must start with https://';
  if (!isPictureLink(link)) {
    return 'The link must end with .jpg, .png, .webp or .gif';
  }
  return null;
}

/// Optional. The app plays video files, not pages such as YouTube.
String? checkVideoLink(String? text, {String? saved}) {
  final link = (text ?? '').trim();
  if (link.isEmpty || link == saved) return null;
  if (!_isSafeLink(link)) return 'The link must start with https://';

  final path = Uri.parse(link).path.toLowerCase();
  if (!videoEndings.any(path.endsWith)) {
    return 'Use a video file that ends with .mp4, .webm or .mov';
  }
  return null;
}

bool _isSafeLink(String link) {
  final uri = Uri.tryParse(link);
  return uri != null && uri.scheme == 'https' && uri.host.contains('.');
}
