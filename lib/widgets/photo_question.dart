import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/profile.dart';
import 'profile_avatar.dart';

/// The last question for a new user: an optional profile photo.
class PhotoQuestion extends StatelessWidget {
  const PhotoQuestion({
    super.key,
    required this.profile,
    required this.photo,
    required this.onPick,
    required this.onRemove,
  });

  final Profile profile;

  /// The chosen photo, or null when there is none yet.
  final Uint8List? photo;

  /// Both are null while saving, which turns the buttons off.
  final VoidCallback? onPick;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          'You can leave this empty and add a photo later.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        Center(
          child: ProfileAvatar(profile: profile, newPhoto: photo),
        ),
        OutlinedButton.icon(
          onPressed: onPick,
          icon: const Icon(Icons.photo_camera_rounded),
          label: Text(photo == null ? 'Add a photo' : 'Change photo'),
        ),
        if (photo != null)
          TextButton(onPressed: onRemove, child: const Text('Remove photo')),
      ],
    );
  }
}
