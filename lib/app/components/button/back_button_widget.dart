
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ripeness_detection_app/app/components/button/icon_button.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';

class XBackButton extends StatelessWidget {
  const XBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        XIconButton(
          icon: CupertinoIcons.back,
          color: Theme.of(context).colorScheme.onPrimary,
          hasBackground: true,
          size: AppConstant.ICON_LARGE,
          onTap: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
