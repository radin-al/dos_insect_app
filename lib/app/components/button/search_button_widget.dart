// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';

class XSearchButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool hasBackground;
  final FocusNode? focusNode;
  const XSearchButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.hasBackground = true,
    this.focusNode
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(1000),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstant.EDGE_GAP / 2,
          vertical: AppConstant.EDGE_GAP / 2,
        ),
        decoration: BoxDecoration(
          color: hasBackground
              ? AppConstant.DISABLED_COLOR.withOpacity(0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(1000),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              size: AppConstant.ICON_SIZE,
            ),
            const XGap(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: AppConstant.EDGE_GAP / 2),
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall!
                      .copyWith(color: color),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
