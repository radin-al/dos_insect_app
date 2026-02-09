// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';

class XModalButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final TextStyle labelTheme;
  // BuildContext context,
  const XModalButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.labelTheme,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: ButtonStyle(
        overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.pressed)) {
            return Theme.of(context).colorScheme.secondary.withOpacity(0.5);
          }
          return null;
        }),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.zero,
        ), // Removes internal padding
        tapTargetSize:
            MaterialTapTargetSize.shrinkWrap, // Shrinks hit target area
        minimumSize: const WidgetStatePropertyAll(
          Size(0, 0),
        ), // Removes default size constraints
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(AppConstant.BORDER_RADIUS_SMALL),
          ),
        ),
      ),
      child: Text(label, style: labelTheme),
    );
  }
}
