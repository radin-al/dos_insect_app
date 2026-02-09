// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';

class XIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool hasBackground;
  final double? size;
  const XIconButton({
    super.key,
    required this.icon,
    required this.color,
    required this.onTap,
    this.size,
    this.hasBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstant.GAP_SMALL,
          vertical: AppConstant.GAP_SMALL,
        ),
        decoration: BoxDecoration(
          color: hasBackground
              ? AppConstant.DISABLED_COLOR.withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(1000),
          // border: BoxBorder.all(width: 1, color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.2))
        ),
        child: Icon(
          icon,
          color: color,
          size: size ?? AppConstant.ICON_SIZE_SMALL,
        ),
        // constraints: const BoxConstraints(), // removes default 48x48 constraint
      ),
    );
  }
}
