import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The Home tab: the dashboard. For now it only links to Member 5's screens.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Opens the suggested workout
          FilledButton(
            onPressed: () => context.push('/suggestion'),
            child: const Text('Suggested workout'),
          ),
          const SizedBox(height: 12),
          // Opens the charts
          OutlinedButton(
            onPressed: () => context.push('/progress'),
            child: const Text('See progress'),
          ),
        ],
      ),
    );
  }
}
