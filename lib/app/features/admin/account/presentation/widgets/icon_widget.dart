// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class XIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final bool hasBackground;
  const XIcon({
    super.key,
    required this.icon,
    required this.size,
    required this.color,
    this.hasBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      color: color,
      size: size,
    );
  }
}
