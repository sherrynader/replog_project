import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/app_colors.dart';
import '../../core/picture_type.dart';
import '../photo_source_sheet.dart';

/// Shows the picked photo or GIF, and lets the admin pick or remove it.
class ExercisePhotoField extends StatefulWidget {
  const ExercisePhotoField({
    super.key,
    required this.photo,
    required this.onChanged,
  });

  /// The picked photo that is not saved yet, or null.
  final Uint8List? photo;
  final ValueChanged<Uint8List?> onChanged;

  @override
  State<ExercisePhotoField> createState() => _ExercisePhotoFieldState();
}

class _ExercisePhotoFieldState extends State<ExercisePhotoField> {
  String? _error;

  Future<void> _pick() async {
    final source = await showPhotoSourceSheet(context);
    if (source == null) return;

    // Camera photos are made smaller. Files from the gallery stay as they
    // are, because resizing a GIF would stop it from moving.
    final isCamera = source == ImageSource.camera;
    String? error;
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: isCamera ? 1200 : null,
        imageQuality: isCamera ? 80 : null,
      );
      if (file == null) return; // nothing chosen

      final photo = await file.readAsBytes();
      if (photo.length > maxPictureBytes) {
        error = 'This file is too big. Choose one under 5 MB.';
      } else if (pictureType(photo) == null) {
        error = 'Choose a JPG, PNG, WEBP or GIF file.';
      } else {
        widget.onChanged(photo);
      }
    } catch (problem) {
      debugPrint('Picking a photo failed: $problem');
      error = 'Could not open the camera or photos.';
    }
    if (mounted) setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) {
    final photo = widget.photo;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (photo != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.memory(
              photo,
              height: 200,
              fit: BoxFit.cover,
              semanticLabel: 'The new photo',
            ),
          ),
        OutlinedButton.icon(
          onPressed: _pick,
          icon: const Icon(Icons.add_photo_alternate_rounded),
          label: Text(photo == null ? 'Upload photo or GIF' : 'Choose another'),
        ),
        if (photo != null)
          TextButton(
            onPressed: () => widget.onChanged(null),
            child: const Text('Remove this photo'),
          ),
        if (_error != null)
          Text(
            _error!,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.error),
          ),
      ],
    );
  }
}
