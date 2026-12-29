import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Lets the user take or choose a profile photo. Returns null without one.
Future<Uint8List?> pickProfilePhoto(BuildContext context) async {
  final source = await showPhotoSourceSheet(context);
  if (source == null) return null;

  // A smaller photo uploads faster
  final file = await ImagePicker().pickImage(
    source: source,
    maxWidth: 600,
    maxHeight: 600,
    imageQuality: 80,
  );
  return file?.readAsBytes();
}

/// Asks where the photo comes from. Returns null when the user closes it.
Future<ImageSource?> showPhotoSourceSheet(BuildContext context) {
  return showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: Theme.of(context).colorScheme.surface,
    showDragHandle: true,
    isScrollControlled: true, // as tall as large text needs
    builder: (context) {
      final style = Theme.of(context).textTheme.bodyLarge;

      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_rounded),
                title: Text('Take a photo', style: style),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded),
                title: Text('Choose from gallery', style: style),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        ),
      );
    },
  );
}
