import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/profile.dart';

/// The user's photo in a circle, or the first letter of the name on orange.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.profile, this.newPhoto});

  final Profile profile;

  /// A photo that was picked but not saved yet. It is shown first.
  final Uint8List? newPhoto;

  @override
  Widget build(BuildContext context) {
    // The ring around the photo, in the colour of the screen
    return Container(
      width: 128,
      height: 128,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        shape: BoxShape.circle,
      ),
      // ClipOval cuts the photo into a circle
      child: ClipOval(
        child: ColoredBox(
          color: AppColors.orange,
          child: _buildInside(context),
        ),
      ),
    );
  }

  Widget _buildInside(BuildContext context) {
    final letter = Padding(
      padding: const EdgeInsets.all(28),
      child: FittedBox(
        child: Text(
          profile.initial,
          style: Theme.of(context).textTheme.displaySmall
              ?.copyWith(color: AppColors.ink),
        ),
      ),
    );
    final photo = newPhoto;
    final url = profile.avatarUrl;

    if (photo != null) return Image.memory(photo, fit: BoxFit.cover);
    if (url == null) return letter;
    return Image.network(
      url,
      fit: BoxFit.cover,
      // Without internet, the letter takes the place of the photo
      errorBuilder: (context, error, stackTrace) => letter,
    );
  }
}
