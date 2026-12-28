import 'package:flutter/material.dart';

/// Keeps the extra cards out of the way until the user asks for them.
class MoreDetail extends StatefulWidget {
  const MoreDetail({super.key, required this.children});

  final List<Widget> children;

  @override
  State<MoreDetail> createState() => _MoreDetailState();
}

class _MoreDetailState extends State<MoreDetail> {
  bool _isOpen = false; // only this widget needs it, so setState is enough

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton.icon(
          onPressed: () => setState(() => _isOpen = !_isOpen),
          icon: Icon(
            _isOpen ? Icons.expand_less_rounded : Icons.expand_more_rounded,
          ),
          label: Text(_isOpen ? 'Less detail' : 'More detail'),
        ),
        if (_isOpen) ...widget.children,
      ],
    );
  }
}
