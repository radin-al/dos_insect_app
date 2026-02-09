// ignore_for_file: deprecated_member_use
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ripeness_detection_app/app/components/gap/custom_gap_widget.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';

class XIconWithLabelButton extends StatelessWidget {
  final String imagePath;
  final String label;
  final VoidCallback onTap;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final bool? isLoading;
  const XIconWithLabelButton({
    super.key,
    required this.imagePath,
    required this.label,
    required this.onTap,
    this.isLoading = false,
    this.foregroundColor = AppConstant.COLOR_WHITE,
    this.backgroundColor = AppConstant.PRIMARY_COLOR,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: CupertinoButton.filled(
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_LARGE),
        color: AppConstant.DISABLED_COLOR.withOpacity(0.12),
        pressedOpacity: 0.8,
        onPressed: !isLoading! ? onTap : () {},
        child: isLoading!
          ? CupertinoActivityIndicator(
              color: Theme.of(context).colorScheme.onPrimary,
            )
          : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(imagePath,
                    height: AppConstant.ICON_SIZE_SMALL,
                    width: AppConstant.ICON_SIZE_SMALL,
                    fit: BoxFit.cover),
                const XGap(),
                Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: foregroundColor),
                ),
              ],
            ),
      ),
    );
  }
}
