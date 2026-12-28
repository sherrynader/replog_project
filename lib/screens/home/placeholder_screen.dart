import 'package:flutter/material.dart';

/// Temporary stand-in for a screen another member has not delivered yet.
/// Delete this file once every placeholder has been replaced.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.name, required this.owner});

  final String name;
  final int owner;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: Center(child: Text('$name: Member $owner')),
    );
  }
}
