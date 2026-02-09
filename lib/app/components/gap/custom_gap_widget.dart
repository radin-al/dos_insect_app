  import 'package:flutter/material.dart';

class XGap extends StatelessWidget {
  final double gap;
  const XGap({super.key, this.gap = 5});

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: gap, height: gap);
  }
}
