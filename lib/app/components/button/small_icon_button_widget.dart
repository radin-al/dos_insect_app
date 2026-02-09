
import 'package:flutter/material.dart';
import 'package:ripeness_detection_app/app/components/button/icon_button.dart';

class XSmallIconButton extends StatelessWidget {
  final VoidCallback onTap;
  final IconData icon;
  const XSmallIconButton({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        XIconButton(
          icon: icon,
          color: Theme.of(context).colorScheme.onPrimary,
          hasBackground: true,
          onTap: onTap,
        ),
      ],
    );
  }
}
