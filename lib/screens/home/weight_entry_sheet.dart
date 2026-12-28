import 'package:flutter/material.dart';

/// The bottom sheet for adding a weight. The form comes in the next phase.
class WeightEntrySheet extends StatelessWidget {
  const WeightEntrySheet({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 240,
      width: double.infinity,
      child: Center(child: Text('Weight entry')),
    );
  }
}
