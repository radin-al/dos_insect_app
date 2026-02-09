
import 'package:flutter/material.dart';
import 'package:ripeness_detection_app/app/config/constant.dart';

class XAppIcon extends StatelessWidget {
  const XAppIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
        'lib/app/core/assets/images/app_logo.png',
          width: AppConstant.APP_LOGO_SIZE,
          height: AppConstant.APP_LOGO_SIZE,
        ),
      ],
    );
  }
}
