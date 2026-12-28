import 'package:flutter/material.dart';

/// The suggested workout. The rules that fill it come in the next phase.
class SuggestionScreen extends StatelessWidget {
  const SuggestionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Suggested workout')),
      body: const Center(child: Text('No suggestion yet')),
    );
  }
}
