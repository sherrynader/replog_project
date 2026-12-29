import 'dart:typed_data';

/// The biggest picture Supabase accepts: 5 MB.
const maxPictureBytes = 5 * 1024 * 1024;

/// Returns jpg, png, gif or webp, or null for any other file.
/// It looks at the first bytes, because a file name can be wrong.
String? pictureType(Uint8List bytes) {
  if (bytes.length < 12) return null;
  final start = String.fromCharCodes(bytes.sublist(0, 12));

  if (bytes[0] == 0xFF && bytes[1] == 0xD8) return 'jpg';
  if (start.startsWith('\x89PNG')) return 'png';
  if (start.startsWith('GIF8')) return 'gif';
  if (start.startsWith('RIFF') && start.endsWith('WEBP')) return 'webp';
  return null;
}
