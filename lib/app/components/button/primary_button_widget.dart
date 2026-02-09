// ignore_for_file: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';

class XButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final bool? isLoading;
  const XButton({
    super.key,
    required this.label,
    required this.onTap,
    this.isLoading = false,
    this.foregroundColor = AppConstant.COLOR_WHITE,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: CupertinoButton.filled(
        borderRadius: BorderRadius.circular(AppConstant. BORDER_RADIUS_LARGE),
        color: backgroundColor ?? Theme.of(context).colorScheme.primary,
        pressedOpacity: 0.8,
        onPressed: !isLoading! ? onTap : () {},
        child: isLoading!
          ? CupertinoActivityIndicator(
              color: AppConstant.COLOR_WHITE,
            )
          : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: foregroundColor, fontWeight: FontWeight.w600),
                ),
              ],
            ),
      ),
    );
  }
}
