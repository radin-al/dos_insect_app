// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';

class XIconButtonWithBG extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final Color backgroundColor;
  const XIconButtonWithBG({
    super.key,
    required this.icon,
    required this.color,
    required this.onTap,
    required this.backgroundColor,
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
          color: backgroundColor,
          borderRadius: BorderRadius.circular(1000),
        ),
        child: Icon(
          icon,
          color: color,
          size: AppConstant.ICON_SIZE_SMALL, // optional
        ),
        // constraints: const BoxConstraints(), // removes default 48x48 constraint
      ),
    );
  }
}
